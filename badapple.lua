-- Bad Apple!! メロディ for CC:Tweaked
-- 使い方: badapple [楽器] [BPM] [ドラム on/off]
--   例: badapple
--       badapple harp 138 off
-- 楽器: harp, bit, flute, bell, chime, pling, guitar, xylophone など
-- 止めるときは Ctrl+T 長押し

local speaker = peripheral.find("speaker")
if not speaker then error("スピーカーが見つかりません。コンピュータの隣に置いてください。", 0) end

local args = { ... }
local instrument = args[1] or "bit"
local bpm = tonumber(args[2]) or 138
local drums = args[3] ~= "off"
local eighth = 60 / bpm / 2 -- 8分音符の長さ(秒)

-- 音名 -> 音ブロックのピッチ (F#3 = 0 ... F#5 = 24)
local semis = { C = 0, D = 2, E = 4, F = 5, G = 7, A = 9, B = 11 }
local function toPitch(name)
  local letter, sharp, oct = name:match("^(%u)(s?)(%d)$")
  assert(letter, "不正な音名: " .. name)
  local midi = (tonumber(oct) + 1) * 12 + semis[letter] + (sharp == "s" and 1 or 0)
  local p = midi - 54 -- F#3 = MIDI 54
  assert(p >= 0 and p <= 24, "音域外: " .. name)
  return p
end

-- 1小節 = 8分音符 x 8。 "音名:長さ" (長さ省略で8分1つ)、r は休符
-- Ds = D#, Fs = F#, ...
local A = {
  "Ds4 F4 Fs4 Gs4 As4:2 Ds5 Cs5",
  "As4:2 Ds4:2 As4 Gs4 Fs4 F4",
  "Ds4 F4 Fs4 Gs4 As4:2 Gs4 Fs4",
  "F4 Ds4 F4 Fs4 F4 Ds4 D4 F4",
  "Ds4 F4 Fs4 Gs4 As4:2 Ds5 Cs5",
  "As4:2 Ds4:2 As4 Gs4 Fs4 F4",
  "Ds4 F4 Fs4 Gs4 As4:2 Gs4 Fs4",
  "F4:2 Fs4:2 Gs4:2 As4:2",
}
local B = {
  "Cs5 Ds5 As4 Gs4 As4:2 Gs4 As4",
  "Cs5 Ds5 As4 Gs4 As4:2 Gs4 As4",
  "Gs4 Fs4 F4 Cs4 Ds4:2 Cs4 Ds4",
  "F4 Fs4 Gs4 As4 Ds4:2 As4 Cs5",
  "Cs5 Ds5 As4 Gs4 As4:2 Gs4 As4",
  "Cs5 Ds5 As4 Gs4 As4:2 Ds5 F5",
  "Fs5 F5 Ds5 Cs5 As4:2 Gs4 As4",
  "Gs4 Fs4 F4 Cs4 Ds4:4",
}
local structure = { A, B, A, B }

-- 8分音符単位のタイムラインに展開
local steps, total = {}, 0
for _, section in ipairs(structure) do
  for _, bar in ipairs(section) do
    local barLen = 0
    for tok in bar:gmatch("%S+") do
      local name, len = tok:match("^([^:]+):?(%d*)$")
      len = tonumber(len) or 1
      if name ~= "r" then steps[total] = toPitch(name) end
      total = total + len
      barLen = barLen + len
    end
    assert(barLen == 8, "小節の長さがおかしい: " .. bar)
  end
end

print(("Bad Apple!! をループ再生中 (%s, BPM %d)  Ctrl+T で停止"):format(instrument, bpm))

local start = os.clock()
local n, loop = 0, 1
while true do
  local i = n % total
  if i == 0 and n > 0 then
    loop = loop + 1
    print(("%d 周目"):format(loop))
  end

  -- 累積時刻で待つので、sleep の丸め(0.05秒単位)があってもテンポがずれない
  local wait = start + n * eighth - os.clock()
  if wait > 0 then sleep(wait) end

  if steps[i] then speaker.playNote(instrument, 1.0, steps[i]) end
  if drums then
    if i % 2 == 0 then
      speaker.playNote("basedrum", 0.8, 0) -- 4つ打ち
    else
      speaker.playNote("hat", 0.3, 12)     -- 裏拍ハイハット
    end
  end
  n = n + 1
end
