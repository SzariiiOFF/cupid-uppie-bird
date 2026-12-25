local cupid = require("cupid")

local bird = {x = 960, y = 500, orgY = 500, w = 64, h = 64, r = 0, yDeadSpace = 6}

local images = {}
local animations = {}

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

local flipped = false
local flippedTimer = 0

local score = 0

local goingUp = false
local gameOver = false

local paused = false
local escapeDebounce = false

local spaceDebounce = false
local seconds = 0

local day = false
local dayTime = 60
local dayTimer = 0

local stars = {}
local starNumber = 1000

local clouds = {}
local backClouds = {}
local cloudSpawnTime = 5
local cloudSpawnTimer = 0

local sun = {x = 0, y = 0, orgX = 1920 / 2, orgY = 0, r = 0}
local moon = {x = 0, y = 0, orgX = 1920 / 2, orgY = 0, r = 0}

local backgroundParalax = 0
local backgroundParalax2 = 0

function love.load()
  math.randomseed(os.time())

  love.graphics.setDefaultFilter("nearest", "nearest") -- Sets filter to "nearest" for better pixel scaling so the immage does not look blurry
  images.bird = love.graphics.newImage("sprites/Bird.png")

  images.sun = love.graphics.newImage("sprites/Sun.png")
  images.moon = love.graphics.newImage("sprites/Moon.png")
  images.cloud1 = love.graphics.newImage("sprites/Cloud01.png")
  images.cloud2 = love.graphics.newImage("sprites/Cloud02.png")

  images.curvedArrow = love.graphics.newImage("sprites/CurvedArrow.png")

  animations.bird = newAnimation(love.graphics.newImage("sprites/Bird.png"), 32, 32, 0.5)
  images.background = love.graphics.newImage("sprites/Background.png")
  images.background2 = love.graphics.newImage("sprites/Background2.png")

  SetupGame()
end

local function GenerateStars()
  for i = 1, starNumber do
    randomX = math.random(0, 1920)
    randomY = math.random(0, 1080)
    stars[i] = {x = randomX, y = randomY, size = 2}
  end
end

-- Cloud Functions --
local maxClouds = 150

local function SpawnCloud()
  for cloudNumber = 1, maxClouds do
    if clouds[cloudNumber] == nil then
      randomScale = math.random(0.75, 1.25)
      randomY = math.random(400, 970)
      randomSpeed = math.random(100, 200)
      randomAlpha = math.random(25, 65) / 100
      if flipped then
        randomY = math.random(100, 750)
        clouds[cloudNumber] = {x = -350, y = randomY, scale = randomScale, speed = randomSpeed, alpha = randomAlpha}
      else
        clouds[cloudNumber] = {x = 1920, y = randomY, scale = randomScale, speed = randomSpeed, alpha = randomAlpha}
      end
      break
    end
  end
end

local function SpawnDummyCloud()
  for cloudNumber = 1, maxClouds do
    if clouds[cloudNumber] == nil then
      randomScale = math.random(0.75, 1.25)
      randomY = math.random(400, 970)
      randomX = math.random(100, 1500)
      randomSpeed = math.random(100, 200)
      randomAlpha = math.random(25, 65) / 100
      if flipped then
        randomY = math.random(100, 750)
        clouds[cloudNumber] = {x = randomX, y = randomY, scale = randomScale, speed = randomSpeed, alpha = randomAlpha}
      else
        clouds[cloudNumber] = {x = randomX, y = randomY, scale = randomScale, speed = randomSpeed, alpha = randomAlpha}
      end
      break
    end
  end
end

local function SpawnBackCloud()
  for cloudNumber = 1, maxClouds do
    if backClouds[cloudNumber] == nil then
      randomScale = math.random(0.75, 1.25)
      randomY = math.random(200, 700)
      randomSpeed = math.random(35, 75)
      randomAlpha = math.random(25, 65) / 100
      if flipped then
        randomY = math.random(400, 900)
        backClouds[cloudNumber] = {x = -350, y = randomY, scale = randomScale, speed = randomSpeed, alpha = randomAlpha}
      else
        backClouds[cloudNumber] = {x = 1920, y = randomY, scale = randomScale, speed = randomSpeed, alpha = randomAlpha}
      end
      break
    end
  end
end

local function SpawnDummyBackCloud()
  for cloudNumber = 1, maxClouds do
    if backClouds[cloudNumber] == nil then
      randomScale = math.random(0.75, 1.25)
      randomY = math.random(200, 700)
      randomX = math.random(100, 1500)
      randomSpeed = math.random(35, 75)
      randomAlpha = math.random(25, 65) / 100
      if flipped then
        randomY = math.random(400, 1000)
        backClouds[cloudNumber] = {x = randomX, y = randomY, scale = randomScale, speed = randomSpeed, alpha = randomAlpha}
      else
        backClouds[cloudNumber] = {x = randomX, y = randomY, scale = randomScale, speed = randomSpeed, alpha = randomAlpha}
      end
      break
    end
  end
end

local function MoveClouds(dt)
  for cloudNumber = 1, maxClouds do
    if clouds[cloudNumber] ~= nil then
      if flipped then
        clouds[cloudNumber].x = clouds[cloudNumber].x + clouds[cloudNumber].speed * dt

        if clouds[cloudNumber].x > 1920 + 750 then
          clouds[cloudNumber] = nil
        end
      else
        clouds[cloudNumber].x = clouds[cloudNumber].x - clouds[cloudNumber].speed * dt

        if clouds[cloudNumber].x < -750 then
          clouds[cloudNumber] = nil
        end
      end
    end
  end
end

local function MoveBackClouds(dt)
  for cloudNumber = 1, maxClouds do
    if backClouds[cloudNumber] ~= nil then
      if flipped then
        backClouds[cloudNumber].x = backClouds[cloudNumber].x + backClouds[cloudNumber].speed * dt

        if backClouds[cloudNumber].x > 1920 + 750 then
          backClouds[cloudNumber] = nil
        end
      else
        backClouds[cloudNumber].x = backClouds[cloudNumber].x - backClouds[cloudNumber].speed * dt

        if backClouds[cloudNumber].x < -750 then
          backClouds[cloudNumber] = nil
        end
      end
    end
  end
end

-- Cloud Functions --

local pipesToSpawn = 6

local function InitializePipes()
  for pipeNumber = 1, pipesToSpawn do
    pipes[pipeNumber] = {x = 0, y = 0, w = 128, h = 256, scoreCount = false, orgPos = 0, pipeNumber = 0, r = 1, g = 1}
  end
end

local function SpawnStartingPipes()
  pos = 1
  pipeNumber = 0
  maxPipes = -1

  if flipped then
    pos = 1920
    for _, pipe in pairs(pipes) do
      max = pos
      min = pos
      pipe.x = math.random(min, max)
      pipe.orgPos = pipe.x
      pipe.y = math.random(100, 800)
      pos = pos + 690

      pipe.scoreCount = false

      pipe.pipeNumber = pipeNumber

      pipeNumber = pipeNumber + 1
      maxPipes = maxPipes + 1
    end
  else
    pos = 1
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
end

local function DespawnPipes()
  for pipeNumber = 1, maxPipes + 1 do
    pipes[pipeNumber] = nil
  end
  maxPipes = -1
end

-- Game Setup --
function SetupGame()
  score = 0
  pipeSpeed = 150

  day = true
  dayTimer = dayTime

  bird.r = 0

  SpawnStartingPipes()

  GenerateStars()

  for cloudNumber = 1, maxClouds do
    clouds[cloudNumber] = nil
  end
  for cloudNumber = 1, maxClouds do
    backClouds[cloudNumber] = nil
  end

  for cloudsToSpawn = 0, math.random(2, 5) do
    SpawnCloud()
  end

  for cloudsToSpawn = 0, math.random(2, 5) do
    SpawnBackCloud()
  end

  for cloudsToSpawn = 0, 25 do
    SpawnDummyBackCloud()
  end

  for cloudsToSpawn = 0, 25 do
    SpawnDummyCloud()
  end
end
-- Game Setup --

-- Map Function --
function map(value, inMin, inMax, outMin, outMax)
  return (value - inMin) * (outMax - outMin) / (inMax - inMin) + outMin
end
-- Map Function --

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
      if flipped then
        currentPipe.x = pipe.x + 690
      else
        currentPipe.x = pipe.x - 690
      end
    end
  end

  currentPipe.y = math.random(100, 800)
end

local function PipeHandler(dt)
  for _, pipe in pairs(pipes) do
    -- Hit Detection --
    for x = 0, bird.w do
      for y = 0, bird.h do
        if flipped then
          if bird.x - x > pipe.x and bird.x < pipe.x + pipe.w then
            if bird.y - y > pipe.y + pipe.h or bird.y - bird.h + bird.yDeadSpace < pipe.y then
              if gameOver == false then
                seconds = 0.4
                gameOver = true
              end
              break
            end
          end
        else
          if bird.x + x > pipe.x and bird.x < pipe.x + pipe.w then
            if bird.y + y > pipe.y + pipe.h or bird.y < pipe.y then
              if gameOver == false then
                seconds = 0.4
                gameOver = true
              end
              break
            end
          end
        end
      end
    end
    -- Hit Detection --

    -- Pipe Movement --
    if flipped then
      pipe.x = pipe.x - pipeSpeed * dt

      if pipe.x < 0 - 128 then
        pipe.scoreCount = false
        ChangePipeNumber(pipe)
        SetNewPipePosition(pipe)
      end
    else
      pipe.x = pipe.x + pipeSpeed * dt

      if pipe.x > 1920 + 128 then
        pipe.scoreCount = false
        ChangePipeNumber(pipe)
        SetNewPipePosition(pipe)
      end
    end
    -- Pipe Movement --

    -- Score Detection --
    if flipped then
      if pipe.x < bird.x and not pipe.scoreCount then
        score = score + 1
        pipe.scoreCount = true
      end
    else
      if pipe.x > bird.x + bird.w  and not pipe.scoreCount then
        score = score + 1
        pipe.scoreCount = true
      end
    end
    -- Score Detection --
  end
end
-- Pipes --

local flippingTimer = -100

local function FlipWorld()
  DespawnPipes()
  flipped = not flipped
  flippingTimer = 1.5
  bird.y = bird.orgY
  --SpawnStartingPipes()
end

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
      if seconds <= 0 then
        SetupGame()
        gameOver = false
        bird.y = 500
      end
    end

    spaceDebounce = true
  else
    spaceDebounce = false
  end

  if seconds > 0 then
    seconds = seconds - dt
  end

  if love.keyboard.isDown("escape") or love.keyboard.isDown("q") then
    if not escapeDebounce then
      paused = not paused
      escapeDebounce = true
    end
  else
    escapeDebounce = false
  end
  -- Keyboard --

  -- Sun and Moon --
  sun.r = map(dayTimer, dayTime, 0, 0, 180)

  if not day then
    sun.r = -sun.r
  end

  local newSunAngle = math.rad(sun.r)

  if flipped then
    sun.orgY = 1080

    sun.x = sun.orgX - 16 * 5
    sun.y = sun.orgY - 16 * 5

    sun.x = sun.x - 900 * math.cos(newSunAngle)
    sun.y = sun.y - 950 * math.sin(newSunAngle)
  else
    sun.orgY = 0

    sun.x = sun.orgX - 16 * 5
    sun.y = sun.orgY - 16 * 5

    sun.x = sun.x + 900 * math.cos(newSunAngle)
    sun.y = sun.y + 950 * math.sin(newSunAngle)
  end

  moon.r = map(dayTimer, dayTime, 0, 0, 180)

  if day then
    moon.r = -moon.r
  end

  local newMoonAngle = math.rad(moon.r)

  if flipped then
    moon.orgY = 1080

    moon.x = moon.orgX - 16 * 5
    moon.y = moon.orgY - 16 * 5

    moon.x = moon.x - 900 * math.cos(newMoonAngle)
    moon.y = moon.y - 950 * math.sin(newMoonAngle)
  else
    moon.orgY = 0

    moon.x = moon.orgX - 16 * 5
    moon.y = moon.orgY - 16 * 5

    moon.x = moon.x + 900 * math.cos(newMoonAngle)
    moon.y = moon.y + 950 * math.sin(newMoonAngle)
  end
  -- Sun and Moon--

  -- Clouds --
  if not paused then
    MoveClouds(dt)
    MoveBackClouds(dt)
  end

  if cloudSpawnTimer <= 0 and day then
    for cloudsToSpawn = 0, math.random(2, 5) do
      SpawnCloud()
    end

    for cloudsToSpawn = 0, math.random(2, 5) do
      SpawnBackCloud()
    end
    cloudSpawnTimer = cloudSpawnTime - math.random(0, 100) / 100
  else
    cloudSpawnTimer = cloudSpawnTimer - dt
  end
  -- Clouds --

  -- Game Over --
  if gameOver then
    bird.y = bird.y - 750 * dt
    bird.r = bird.r + 25 * dt
  end

  if gameOver or paused then
    return
  end
  -- Game Over --

  if flipped then
    if backgroundParalax < 0 then
      backgroundParalax = 1920
    else
      backgroundParalax = backgroundParalax - pipeSpeed / 3 * dt
    end

    if backgroundParalax2 < 0 then
      backgroundParalax2 = 1920
    else
      backgroundParalax2 = backgroundParalax2 - pipeSpeed / 2 * dt
    end
  else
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
  end

  -- Bird Movement --
  if not goingUp then
    if flipped then
      bird.y = bird.y + 3.5 * 100 * dt
    else
      bird.y = bird.y - 3.5 * 100 * dt
    end
  end

  if goingUp then
    if flipped then
      bird.y = bird.y - 3.5 * 100 * dt
    else
      bird.y = bird.y + 3.5 * 100 * dt
    end
    goingUp = false
  end

  if flipped then
    if bird.y - bird.h < 0 or bird.y > 1080 then
      if not gameOver then
        seconds = 0.4
      end
      gameOver = true
    end
  else
    if bird.y < 0 or bird.y + bird.h > 1080 then
      if not gameOver then
        seconds = 0.4
      end
      gameOver = true
    end
  end
  -- Bird Movement --

  -- Bird Animations --
  if not gameOver then
    animations.bird.currentTime = animations.bird.currentTime + dt
    if animations.bird.currentTime >= animations.bird.duration then
        animations.bird.currentTime = animations.bird.currentTime - animations.bird.duration
    end
  end
  -- Bird Animations --

  -- Day and Night cycle --
  dayTimer = dayTimer - dt

  if dayTimer <= 0 then
    day = not day
    GenerateStars()
    dayTimer = dayTime

    if flippedTimer >= 1 then
      FlipWorld()
      flippedTimer = 0
      dayTimer = dayTimer + 1.5
    else
      flippedTimer = flippedTimer + 1
    end
  end
  -- Day and Night cycle --

  if flippingTimer <= 0 and flippingTimer >= -50 then
    flippingTimer = -100
    InitializePipes()
    SpawnStartingPipes()
  end

  if flippingTimer > 0 then
    bird.y = bird.orgY
    flippingTimer = flippingTimer - dt
    DespawnPipes()
  end

  Difficulty()
  PipeHandler(dt)
end

local function CheckAndSaveHighScore()
  local lastHighScore = cupid.load("highscore", 0)

  if score > lastHighScore then
    cupid.save("highscore", score)
    return score
  end

  return lastHighScore
end

function love.draw()
  local flippedScale = 0
  local flippedYPos = 0

  -- Background --
  love.graphics.setColor(1, 1, 1)

  if day then
    love.graphics.clear(0.4, 0.8, 1)
  else
    love.graphics.clear(0.15, 0.1, 0.25)
    for i = 1, starNumber do
      love.graphics.circle("fill", stars[i].x, stars[i].y, stars[i].size)
    end
  end

  -- Sun and Moon--
  love.graphics.draw(images.sun, sun.x, sun.y, 0, 5, 5)
  love.graphics.draw(images.moon, moon.x, moon.y, 0, 5, 5)
  -- Sun and Moon--

  -- Back Clouds --
  if flipped then
    flippedScale = -1
  else
    flippedScale = 1
  end

  for cloudNumber = 1, maxClouds do
    if backClouds[cloudNumber] ~= nil then
      love.graphics.setColor(1, 1, 1, backClouds[cloudNumber].alpha)
      love.graphics.draw(images.cloud1, backClouds[cloudNumber].x, backClouds[cloudNumber].y, 0, 1 * backClouds[cloudNumber].scale, 1 * backClouds[cloudNumber].scale * flippedScale)
    end
  end
  -- Back Clouds --

  -- Parallax Background --
  if flipped then
    flippedScale = -2
    flippedYPos = 1080
  else
    flippedScale = 2
    flippedYPos = 0
  end

  love.graphics.setColor(1, 1, 1)
  love.graphics.draw(images.background, backgroundParalax, flippedYPos, 0, 2, flippedScale)
  love.graphics.draw(images.background, backgroundParalax - 1920, flippedYPos, 0, 2, flippedScale)
  love.graphics.draw(images.background2, backgroundParalax2, flippedYPos, 0, 2, flippedScale)
  love.graphics.draw(images.background2, backgroundParalax2 - 1920, flippedYPos, 0, 2, flippedScale)
  -- Parallax Background --

  -- Clouds --
  if flipped then
    flippedScale = -1
  else
    flippedScale = 1
  end

  for cloudNumber = 1, maxClouds do
    if clouds[cloudNumber] ~= nil then
      love.graphics.setColor(1, 1, 1, clouds[cloudNumber].alpha)
      love.graphics.draw(images.cloud1, clouds[cloudNumber].x, clouds[cloudNumber].y, 0, 3 * clouds[cloudNumber].scale, 3 * clouds[cloudNumber].scale * flippedScale)
    end
  end
  -- Clouds --
  -- Background --

  -- Bird --
  if flipped then
    flippedScale = -2
  else
    flippedScale = 2
  end

  love.graphics.setColor(1, 1, 1)
  local scaleX = bird.w / images.bird:getWidth()
  local scaleY = bird.h / images.bird:getHeight()
  --love.graphics.draw(images.bird, bird.x, bird.y, 0, -scaleX, -scaleY)
  local spriteNum = math.floor(animations.bird.currentTime / animations.bird.duration * #animations.bird.quads) + 1

  if animations.bird.quads[spriteNum] == nil then
    spriteNum = 1
  end

  love.graphics.draw(animations.bird.spriteSheet, animations.bird.quads[spriteNum], bird.x, bird.y, bird.r, flippedScale)
  -- Bird --

  -- Pipes --
  love.graphics.setColor(0, 0.5, 0.25)
  for _, pipe in pairs(pipes) do
    -- Top pipe --
    love.graphics.setColor(0, 0.55, 0.15)
    love.graphics.rectangle("fill", pipe.x, pipe.y, pipe.w, -1080)
    love.graphics.setColor(0, 0.575, 0.20)
    love.graphics.rectangle("fill", pipe.x + 25, pipe.y, pipe.w - 50, -1080)
    love.graphics.setColor(0, 0.6, 0.20)
    love.graphics.rectangle("fill", pipe.x + 48, pipe.y, pipe.w - 96, -1080)

    love.graphics.setColor(0, 0.425, 0.20)
    love.graphics.rectangle("fill", pipe.x - 32, pipe.y, pipe.w + 64, -32)
    love.graphics.setColor(0, 0.45, 0.20)
    love.graphics.rectangle("fill", pipe.x, pipe.y, pipe.w, -32)
    love.graphics.setColor(0, 0.475, 0.15)
    love.graphics.rectangle("fill", pipe.x + 32, pipe.y, pipe.w - 64, -32)
    -- Top pipe --

    -- Bottom pipe --
    love.graphics.setColor(0, 0.55, 0.15)
    love.graphics.rectangle("fill", pipe.x, pipe.y + pipe.h, pipe.w, 1080)
    love.graphics.setColor(0, 0.575, 0.20)
    love.graphics.rectangle("fill", pipe.x + 25, pipe.y + pipe.h, pipe.w - 50, 1080)
    love.graphics.setColor(0, 0.6, 0.20)
    love.graphics.rectangle("fill", pipe.x + 48, pipe.y + pipe.h, pipe.w - 96, 1080)

    love.graphics.setColor(0, 0.425, 0.20)
    love.graphics.rectangle("fill", pipe.x - 32, pipe.y + pipe.h, pipe.w + 64, -32)
    love.graphics.setColor(0, 0.45, 0.20)
    love.graphics.rectangle("fill", pipe.x, pipe.y + pipe.h, pipe.w, -32)
    love.graphics.setColor(0, 0.475, 0.15)
    love.graphics.rectangle("fill", pipe.x + 32, pipe.y + pipe.h, pipe.w - 64, -32)
    -- Bottom pipe --
  end
  -- Pipes --

  -- Score --
  love.graphics.setColor(1, 1, 1)
  love.graphics.print("Score: ", 960, 0, 0, 4, 4)
  love.graphics.print(score, 1125, 0, 0, 4, 4)
  -- Score --

  -- Flipping Animation --
  love.graphics.setColor(0, 0, 0)
  if flippingTimer > 0 then
    love.graphics.rectangle("fill", 0, 0, 1920, 1080)
    love.graphics.setColor(1, 1, 1)
    love.graphics.draw(images.curvedArrow, 1920 / 2 - 32 * 7, 1080 / 2 - 32 * 7, 0, 10, 10)
    love.graphics.draw(images.curvedArrow, 1920 / 2 + 32 * 7, 1080 / 2 + 32 * 7, math.rad(180), 10, 10)
  end
  -- Flipping Animation --

  if gameOver then
    love.graphics.setColor(0, 0, 0, 0.75)
    love.graphics.rectangle("fill", 0, 0, 1920, 1080)
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Game Over", 600, 100, 0, 10, 10)
    love.graphics.print('Press "space" to play again', 400, 500, 0, 7, 7)
    love.graphics.print("Highscore:", 600, 700, 0, 7, 7)
    love.graphics.print(CheckAndSaveHighScore(), 1100, 700, 0, 7, 7)
  end

  if paused and not gameOver then
    love.graphics.setColor(0, 0, 0, 0.25)
    love.graphics.rectangle("fill", 0, 0, 1920, 1080)
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Pause", 800, 100, 0, 10, 10)
  end
end

-- Animation Functions --
function newAnimation(image, width, height, duration)
    local animation = {}
    animation.spriteSheet = image;
    animation.quads = {};

    for y = 0, image:getHeight() - height, height do
        for x = 0, image:getWidth() - width, width do
            table.insert(animation.quads, love.graphics.newQuad(x, y, width, height, image:getDimensions()))
        end
    end

    animation.duration = duration or 1
    animation.currentTime = 0

    return animation
end
-- Animation Functions --
