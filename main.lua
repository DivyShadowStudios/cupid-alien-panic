local player = {x = 480, y = 560, speed = 300}
local playerSprite
local bulletSprite
local bullets = {}

function love.load()
  playerSprite = love.graphics.newImage("Sprites/player.png")
  bulletSprite = love.graphics.newImage("Sprites/bullet.png")
end

function shoot()
  local bullet = {x = player.x, y = player.y - 20, speed = 500}

  table.insert(bullets, bullet)
end

function love.update(dt)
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
end

function love.draw()
  love.graphics.draw(playerSprite, player.x, player.y, 0, 1, 1, 16, 16)

  for _, bullet in ipairs(bullets) do
    love.graphics.draw(bulletSprite, bullet.x, bullet.y, 0, 1, 1, 16, 16)
  end
end

function love.keypressed(key)
  if key == "space" or key == "up" then
    shoot()
  end
end
