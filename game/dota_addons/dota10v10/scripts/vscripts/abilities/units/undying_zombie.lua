local BUCKET_SOLDIER_STATE_IDLE				= 0
local BUCKET_SOLDIER_STATE_ATTACKING		= 1
local BUCKET_SOLDIER_STATE_LEASHED			= 2
local BUCKET_SOLDIER_STATE_SCREAM_ATTACK	= 3

_G.WINTER2022_BUCKET_SOLDIERS_MAX = 1
_G.WINTER2022_BUCKET_SOLDIERS_MAX_HOME = 0
_G.WINTER2022_BUCKET_SOLDIERS_INTERVAL = 10.0
_G.WINTER2022_BUCKET_SOLDIER_AGGRO_RANGE = 800
_G.WINTER2022_BUCKET_SOLDIER_LEASH_RANGE = 600
_G.WINTER2022_BUCKET_SOLDIER_LEASHING_REACTIVATE_RANGE = 1200
_G.WINTER2022_BUCKET_SOLDIER_MAX_LEASH_TIME = 1
_G.WINTER2022_BUCKET_SOLDIER_MAINTAIN_RANGE = 150

if CBucketSoldier == nil then
	CBucketSoldier = class({})
end

function Spawn( entityKeyValues )
	if not IsServer() or thisEntity == nil then return end

	thisEntity:SetContextThink( "BucketSoldierThink", BucketSoldierThink, 0.1 )
	thisEntity.AI = CBucketSoldier( thisEntity )
end

function BucketSoldierThink()
	if IsServer() == false then return -1 end

	local fThinkTime = thisEntity.AI:BotThink()
	return fThinkTime or 0.1
end

function CBucketSoldier:constructor( me )
    self.me = me
    self.hBucket = me:GetOwner() 
    
    self.flNextPatrolTime = GameRules:GetGameTime() + 1
    self.nState = BUCKET_SOLDIER_STATE_IDLE
    self.hAttackTarget = nil
    -- Инициализируем позицию сразу при создании
    self.vInitialSpawnPos = me:GetAbsOrigin()
end

function CBucketSoldier:ChangeBotState( nNewState )
	if self.nState ~= nNewState then
		if nNewState == BUCKET_SOLDIER_STATE_IDLE then
			self.flNextPatrolTime = GameRules:GetGameTime() + 1
		elseif nNewState == BUCKET_SOLDIER_STATE_LEASHED then
			self:LeashToBucket()
		end
	end
	self.nState = nNewState
end

function CBucketSoldier:BotThink()
    if self.me == nil or self.me:IsNull() or ( not self.me:IsAlive() ) then
        return -1
    end

    -- Обновляем позицию привязки, если "корзина" существует
    if self.hBucket ~= nil and not self.hBucket:IsNull() then
        self.vInitialSpawnPos = self.hBucket:GetAbsOrigin()
    end

	if self.nState == BUCKET_SOLDIER_STATE_IDLE then
		if self:ShouldLeash() then
			self:ChangeBotState( BUCKET_SOLDIER_STATE_LEASHED )
			return 0.1
		end

		local hTarget = self:FindBestTarget()
		if hTarget ~= nil then
			self.hAttackTarget = hTarget
			self:ChangeBotState( BUCKET_SOLDIER_STATE_ATTACKING )
			return 0.1
		end

		if GameRules:GetGameTime() > self.flNextPatrolTime then
			local flWaitTime = self:PatrolBucket()
			self.flNextPatrolTime = GameRules:GetGameTime() + flWaitTime
		end
	elseif self.nState == BUCKET_SOLDIER_STATE_ATTACKING then
		if self:ShouldLeash() then
			self:ChangeBotState( BUCKET_SOLDIER_STATE_LEASHED )
			return 0.1
		end

		if self.hAttackTarget == nil or self.hAttackTarget:IsNull() or not self.hAttackTarget:IsAlive() then
			self:ChangeBotState( BUCKET_SOLDIER_STATE_IDLE )
			return 0.1
		end

		self:AttackTarget( self.hAttackTarget )
	elseif self.nState == BUCKET_SOLDIER_STATE_LEASHED then
		if not self:ShouldLeash() then
            self:ChangeBotState( BUCKET_SOLDIER_STATE_IDLE )
			return 0.1
		end
        self.me:MoveToPosition(self.vInitialSpawnPos)
	end

	return 0.1
end

function CBucketSoldier:LeashToBucket()
	self.flMaxLeashTime = GameRules:GetGameTime() + WINTER2022_BUCKET_SOLDIER_MAX_LEASH_TIME
end

function CBucketSoldier:AttackTarget( hTarget )
	self.me:MoveToTargetToAttack(hTarget)
end

function CBucketSoldier:PatrolBucket()
    local base_pos = self.vInitialSpawnPos or self.me:GetAbsOrigin()
    
    -- Генерация безопасного вектора
    local vRandomOffset = RandomVector( RandomInt( 50, WINTER2022_BUCKET_SOLDIER_MAINTAIN_RANGE ) )
    local vTargetPos = base_pos + vRandomOffset
    
    -- ГЛАВНЫЙ ФИКС: Установка корректной Z-координаты для предотвращения ошибки типа 
    vTargetPos = GetGroundPosition(vTargetPos, self.me)

    if vTargetPos then
        local flDist = ( vTargetPos - self.me:GetAbsOrigin() ):Length2D()
        -- Используем стандартный MoveToPosition для патруля, чтобы избежать конфликтов агрессии
        self.me:MoveToPosition(vTargetPos)
        
        local speed = self.me:GetIdealSpeed()
        return (speed > 0) and (flDist / speed) or 0.5
    end

    return 0.5
end

function CBucketSoldier:FindBestTarget()
	local fSearchRadius = WINTER2022_BUCKET_SOLDIER_AGGRO_RANGE + (self.me:Script_GetAttackRange() / 2)
    local vSearchOrigin = (self.hBucket and not self.hBucket:IsNull()) and self.hBucket:GetAbsOrigin() or self.me:GetAbsOrigin()

	local Units = FindUnitsInRadius( self.me:GetTeamNumber(), vSearchOrigin, nil, fSearchRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS + DOTA_UNIT_TARGET_FLAG_NO_INVIS, FIND_CLOSEST, false )
	
	if #Units > 0 then
		for _,hUnit in pairs( Units ) do
			if hUnit and not hUnit:IsNull() and hUnit:IsAlive() and not hUnit:IsInvulnerable() then
				return hUnit -- Возвращаем первую валидную цель
			end
		end
	end
	return nil
end

function CBucketSoldier:ShouldLeash()
	local flDist = ( self.vInitialSpawnPos - self.me:GetAbsOrigin() ):Length2D()
	return flDist >= WINTER2022_BUCKET_SOLDIER_LEASH_RANGE
end