local player = {x = 480, y = 560, speed = 300}
local aliens = {}
local alienDirection = 1
local alienSpeed = 70
local wave = 1
local bullets = {}
local playerSprite
local bulletSprite
local alienSprite
local shootCooldown = 0.2
local shootTimer = 0
local score = 0

function love.load()
  love.graphics.setBackgroundColor(0.025, 0.015, 0.07)

  playerSprite = love.graphics.newImage("Sprites/player.png")
  bulletSprite = love.graphics.newImage("Sprites/bullet.png")
  alienSprite = love.graphics.newImage("Sprites/alien.png")

  createWave()
end

function createWave()
  aliens = {}

  local columns = 8
  local rows = 3

  local spacingX = 80
  local spacingY = 70

  local startX = 160
  local startY = 120

  for row = 1, rows do
    for col = 1, columns do
      local alien = {x = startX + (col - 1) * spacingX, y = startY + (row - 1) * spacingY, alive = true, width = 64, height = 64}
      table.insert(aliens, alien)
    end
  end

  alienDirection = 1
  alienSpeed = 70 + (wave - 1) * 15
end

function checkCollision(a, b)
  return
    a.x - a.width / 2 < b.x + b.width / 2 and
    a.x + a.width / 2 > b.x - b.width / 2 and
    a.y - a.height / 2 < b.y + b.height / 2 and
    a.y + a.height / 2 > b.y - b.height / 2
end

function shoot()
  local bullet = {x = player.x, y = player.y - 20, speed = 500, width = 12, height = 12}

  table.insert(bullets, bullet)
end

function love.update(dt)
  local hitEdge = false

  for _, alien in ipairs(aliens) do
    if alien.alive then
      alien.x = alien.x + alienSpeed * alienDirection * dt

      if alien.x >= 928 or alien.x <= 32 then
        hitEdge = true
      end
    end
  end

  if hitEdge then
    alienDirection = -alienDirection

    for _, alien in ipairs(aliens) do
      if alien.alive then
        alien.y = alien.y + 20
      end
    end
  end

  if love.keyboard.isDown("a") or love.keyboard.isDown("left") then
    player.x = player.x - player.speed * dt
  end

  if love.keyboard.isDown("d") or love.keyboard.isDown("right") then
    player.x = player.x + player.speed * dt
  end

  player.x = math.max(16, player.x)
  player.x = math.min(944, player.x)

  for i = #bullets, 1, -1 do
    local bullet = bullets[i]

    bullet.y = bullet.y - bullet.speed * dt

    if bullet.y < -32 then
      table.remove(bullets, i)
    end
  end

  for i = #bullets, 1, -1 do
    local bullet = bullets[i]

    for _, alien in ipairs(aliens) do
      if alien.alive then

        local alienBox = {x = alien.x, y = alien.y, width = 64, height = 64}

        if checkCollision(bullet, alienBox) then
          table.remove(bullets, i)

          alien.alive = false
          score = score + 100

          break
        end

      end
    end

    local aliveCount = 0

    for _, alien in ipairs(aliens) do
      if alien.alive then
        aliveCount = aliveCount + 1
      end
    end

    if aliveCount == 0 then
      wave = wave + 1
      createWave()
    end
  end

  shootTimer = shootTimer - dt

  if love.keyboard.isDown("space") or love.keyboard.isDown("up") then
    if shootTimer <= 0 then
      shoot()
      shootTimer = shootCooldown
    end
  end
end

function love.draw()
  love.graphics.setColor(1, 1, 1)

  love.graphics.draw(playerSprite, player.x, player.y, 0, 1, 1, 16, 16)

  for _, bullet in ipairs(bullets) do
    love.graphics.draw(bulletSprite, bullet.x, bullet.y, 0, 0.5, 0.5, 16, 16)
  end

  for _, alien in ipairs(aliens) do
    if alien.alive then
      love.graphics.draw(alienSprite, alien.x, alien.y, 0, 2, 2, 16, 16)
    end
  end

  love.graphics.setColor(1, 1, 1)
  love.graphics.print("SCORE: " .. score, 20, 20)
  love.graphics.print("WAVE: " .. wave, 20, 45)
end
