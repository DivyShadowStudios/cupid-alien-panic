local player = {x = 480, y = 560, speed = 300}
local alien = {x = 480, y = 120, speed = 120, direction = 1, alive = true}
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
  if alien.alive then
    alien.x = alien.x + alien.speed * alien.direction * dt

    if alien.x >= 944 then
      alien.direction = -1
    elseif alien.x <= 16 then
      alien.direction = 1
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

    local alienBox = {x = alien.x, y = alien.y, width = 64, height = 64}

    if alien.alive and checkCollision(bullet, alienBox) then
      table.remove(bullets, i)
      score = score + 100
      alien.alive = false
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

  if alien.alive then
    love.graphics.draw(alienSprite, alien.x, alien.y, 0, 2, 2, 16, 16)
  end

  love.graphics.setColor(1, 1, 1)
  love.graphics.print("SCORE: " .. score, 20, 20)
end
