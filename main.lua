local bird = {x = 960, y = 500, w = 64, h = 64}
local images = {}

local pipes = {
  {x = 100, y = 400, w = 128, h = 256, scoreCount = false, orgPos = 0, pipeNumber = 0, r = 1, g = 0},
  {x = 100, y = 400, w = 128, h = 256, scoreCount = false, orgPos = 0, pipeNumber = 1, r = 0, g = 1},
  {x = 100, y = 400, w = 128, h = 256, scoreCount = false, orgPos = 0, pipeNumber = 2, r = 1, g = 1},
  {x = 100, y = 400, w = 128, h = 256, scoreCount = false, orgPos = 0, pipeNumber = 3, r = 0, g = 0},
  {x = 100, y = 400, w = 128, h = 256, scoreCount = false, orgPos = 0, pipeNumber = 3, r = 0, g = 0.5},
  {x = 100, y = 400, w = 128, h = 256, scoreCount = false, orgPos = 0, pipeNumber = 3, r = 0.5, g = 0},
}

local maxPipes = -1
local pipeSpeed = 150

local score = 0

local goingUp = false
local gameOver = false

local paused = false
local escapeDebounce = false

local spaceDebounce = false

function love.load()
  math.randomseed(os.time())

  love.graphics.setDefaultFilter("nearest", "nearest") -- Sets filter to "nearest" for better pixel scaling so the immage does not look blurry
  images.bird = love.graphics.newImage("sprites/Bird.png")
  images.background = love.graphics.newImage("sprites/Background.png")
  images.background2 = love.graphics.newImage("sprites/Background2.png")

  SetupGame()
end

-- Game Setup --
function SetupGame()
  score = 0
  pipeSpeed = 150

  pos = 1
  pipeNumber = 0
  maxPipes = -1
  for _, pipe in pairs(pipes) do

    max = -pos
    min = -pos
    pipe.x = math.random(min, max)
    pipe.orgPos = pipe.x
    pipe.y = math.random(100, 800)
    pos = pos + 690

    pipe.scoreCount = false

    pipe.pipeNumber = pipeNumber

    pipeNumber = pipeNumber + 1
    maxPipes = maxPipes + 1
  end
end
-- Game Setup --

-- Pipes --
local function ChangePipeNumber(currentPipe)
  currentPipeNumber = currentPipe.pipeNumber
  for _, pipe in pairs(pipes) do
    if pipe.pipeNumber == currentPipeNumber then
      pipe.pipeNumber = maxPipes
    else
      pipe.pipeNumber = pipe.pipeNumber - 1
    end
  end
end

local function SetNewPipePosition(currentPipe)
  for _, pipe in pairs(pipes) do
    if pipe.pipeNumber == maxPipes - 1 then
      currentPipe.x = pipe.x - 690
    end
  end

  currentPipe.y = math.random(100, 800)
end

local function PipeHandler(dt)
  for _, pipe in pairs(pipes) do
    -- Hit Detection --
    for x = 0, bird.w do
      for y = 0, bird.h do
        if bird.x + x > pipe.x and bird.x < pipe.x + pipe.w then
          if bird.y + y > pipe.y + pipe.h or bird.y < pipe.y then
            gameOver = true
            break
          end
        end
      end
    end
    -- Hit Detection --

    -- Pipe Movement --
    pipe.x = pipe.x + pipeSpeed * dt

    if pipe.x > 1920 + 128 then
      pipe.scoreCount = false
      ChangePipeNumber(pipe)
      SetNewPipePosition(pipe)
    end
    -- Pipe Movement --

    -- Score Detection --
    if pipe.x > bird.x + bird.w  and not pipe.scoreCount then
      score = score + 1
      pipe.scoreCount = true
    end
    -- Score Detection --
  end
end
-- Pipes --

local function Difficulty()
  if score < 5 then
    pipeSpeed = 150
  elseif score < 15 then
    pipeSpeed = 175
  elseif score < 30 then
    pipeSpeed = 200
  elseif score < 75 then
    pipeSpeed = 250
  else
    pipeSpeed = 300
  end
end

function love.update(dt)
  -- Keyboard --
  if love.keyboard.isDown("space") then
    if not gameOver then
      goingUp = true
    end

    if not spaceDebounce and gameOver then
      SetupGame()
      gameOver = false
      bird.y = 500
    end

    spaceDebounce = true
  else
    spaceDebounce = false
  end

  if love.keyboard.isDown("escape") then
    if not escapeDebounce then
      paused = not paused
      escapeDebounce = true
    end
  else
    escapeDebounce = false
  end
  -- Keyboard --

  -- Game Over --
  if gameOver then
    bird.y = bird.y - 250 * dt
  end

  if gameOver or paused then
    return
  end
  -- Game Over --

  if backgroundParalax > 1920 then
    backgroundParalax = 0
  else
    backgroundParalax = backgroundParalax + pipeSpeed / 3 * dt
  end

  if backgroundParalax2 > 1920 then
    backgroundParalax2 = 0
  else
    backgroundParalax2 = backgroundParalax2 + pipeSpeed / 2 * dt
  end

  -- Bird Movement --
  if not goingUp then
    bird.y = bird.y - 3.5 * 100 * dt
  end

  if goingUp then
    bird.y = bird.y + 3.5 * 100 * dt
    goingUp = false
  end

  if bird.y < 0 or bird.y + bird.h > 1080 then
    gameOver = true
  end
  -- Bird Movement --

  Difficulty()
  PipeHandler(dt)
end

backgroundParalax = 0
backgroundParalax2 = 0

function love.draw()
  -- Background --
  love.graphics.clear(0.15, 0.2, 0.5)
  love.graphics.setColor(1, 1, 1)
  love.graphics.draw(images.background, backgroundParalax, 0, 0, 2, 2)
  love.graphics.draw(images.background, backgroundParalax - 1920, 0, 0, 2, 2)
  love.graphics.draw(images.background2, backgroundParalax2, 0, 0, 2, 2)
  love.graphics.draw(images.background2, backgroundParalax2 - 1920, 0, 0, 2, 2)
  -- Background --

  -- Bird --
  love.graphics.setColor(1, 1, 1)
  local scaleX = bird.w / images.bird:getWidth()
  local scaleY = bird.h / images.bird:getHeight()
  love.graphics.draw(images.bird, bird.x, bird.y, 0, scaleX, scaleY)
  -- Bird --

  -- Pipes --
  love.graphics.setColor(0, 0.5, 0.25)
  for _, pipe in pairs(pipes) do
    love.graphics.setColor(0, 0.55, 0.15)
    -- Top pipe --
    love.graphics.rectangle("fill", pipe.x, pipe.y, pipe.w, -1080)
    love.graphics.rectangle("fill", pipe.x - 32, pipe.y, pipe.w + 64, -32)
    -- Top pipe --

    -- Bottom pipe --
    love.graphics.rectangle("fill", pipe.x, pipe.y + pipe.h, pipe.w, 1080)
    love.graphics.rectangle("fill", pipe.x - 32, pipe.y + pipe.h, pipe.w + 64, -32)
    -- Bottom pipe --
  end
  -- Pipes --

  -- Score --
  love.graphics.setColor(1, 1, 1)
  love.graphics.print("Score: ", 960, 0, 0, 4, 4)
  love.graphics.print(score, 1125, 0, 0, 4, 4)
  -- Score --

  if gameOver then
    love.graphics.setColor(0, 0, 0, 0.75)
    love.graphics.rectangle("fill", 0, 0, 1920, 1080)
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Game Over", 600, 100, 0, 10, 10)
    love.graphics.print('Press "space" to play again', 400, 500, 0, 7, 7)
  end

  if paused and not gameOver then
    love.graphics.setColor(0, 0, 0, 0.25)
    love.graphics.rectangle("fill", 0, 0, 1920, 1080)
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Pause", 800, 100, 0, 10, 10)
  end
end
