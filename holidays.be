# @name Holiday
# @desc Day-of holiday pixel art & celebrations via Home Assistant MQTT (52x16 & 32x8)
# @version 1.0
# @config test_holiday number "Test holiday (0=Auto, 1-14)" default=0 min=0 max=14
# @config always_show bool "Always show (preview mode)" default=false

import json

class Holiday
  var active
  var holiday_key
  var holiday_title
  var start_ms
  var show_count
  var current_text
  var text_w
  var test_keys

  # Interactive Select-button state
  var burst_mode
  var burst_start_ms
  var burst_roll
  var gh_shadow

  # Config
  var test_holiday
  var always_show

  def init()
    self.active = false
    self.holiday_key = ""
    self.holiday_title = ""
    self.start_ms = 0
    self.show_count = 0
    self.current_text = ""
    self.text_w = 0
    self.burst_mode = false
    self.burst_start_ms = 0
    self.burst_roll = 0
    self.gh_shadow = false

    self.test_keys = [
      "", "new_years", "mlk", "groundhog", "valentines",
      "mardi_gras", "st_patricks", "easter", "mothers_day",
      "memorial_day", "juneteenth", "fathers_day", "july4",
      "veterans_day", "thanksgiving"
    ]

    self.test_holiday = store.get("test_holiday")
    if self.test_holiday == nil self.test_holiday = 0 end

    self.always_show = store.get("always_show")
    if self.always_show == nil self.always_show = false end

    self.pick_message()
  end

  def setup()
    mqtt.subscribe("awtrix/celebration", def (topic, payload)
      var data = json.load(payload)
      if data == nil || !isinstance(data, map) return end

      if data.find("type") != nil && data["type"] == "holiday"
        self.active = true
        self.holiday_key = (data.find("key") != nil) ? str(data["key"]) : "new_years"
        self.holiday_title = (data.find("title") != nil) ? str(data["title"]) : "HOLIDAY"
        self.start_ms = now_ms()
        self.pick_message()
      else
        self.active = false
      end
    end)
  end

  def effective_key()
    if self.test_holiday >= 1 && self.test_holiday <= 14
      return self.test_keys[self.test_holiday]
    end
    if self.active && self.holiday_key != ""
      return self.holiday_key
    end
    return "new_years"
  end

  def should_show()
    if self.test_holiday > 0 return true end
    if self.active return true end
    return self.always_show
  end

  def header_for(k)
    if k == "new_years" return "HAPPY " + str(year()) + "!" end
    if k == "mlk" return "MLK DAY" end
    if k == "groundhog" return "GROUNDHOG" end
    if k == "valentines" return "LOVE DAY!" end
    if k == "mardi_gras" return "MARDI GRAS" end
    if k == "st_patricks" return "ST. PAT'S!" end
    if k == "easter" return "EASTER!" end
    if k == "mothers_day" return "MOM'S DAY!" end
    if k == "memorial_day" return "MEMORIAL" end
    if k == "juneteenth" return "JUNETEENTH" end
    if k == "fathers_day" return "DAD'S DAY!" end
    if k == "july4" return "JULY 4TH!" end
    if k == "veterans_day" return "VETERANS" end
    if k == "thanksgiving" return "THANKFUL!" end
    return "CELEBRATE!"
  end

  def header_color(k)
    if k == "new_years" return 0xFFDD33 end
    if k == "mlk" return 0xFFCC44 end
    if k == "groundhog" return 0xCC9955 end
    if k == "valentines" return 0xFF4488 end
    if k == "mardi_gras" return 0xBB55FF end
    if k == "st_patricks" return 0x33EE55 end
    if k == "easter" return 0xFF88DD end
    if k == "mothers_day" return 0xEE55FF end
    if k == "memorial_day" return 0xFF4444 end
    if k == "juneteenth" return 0xFFCC22 end
    if k == "fathers_day" return 0x44AAFF end
    if k == "july4" return 0xFF3344 end
    if k == "veterans_day" return 0x4499FF end
    if k == "thanksgiving" return 0xFF8822 end
    return 0xFFFFFF
  end

  def text_color(k, idx)
    if k == "new_years" return (idx % 2 == 0) ? 0x44EEFF : 0xFF66CC end
    if k == "mlk" return (idx % 2 == 0) ? 0xFFFFFF : 0x66BBFF end
    if k == "groundhog" return (idx % 2 == 0) ? 0x66DD55 : 0xFFEE55 end
    if k == "valentines" return (idx % 2 == 0) ? 0xFF99CC : 0xFF3355 end
    if k == "mardi_gras" return (idx % 2 == 0) ? 0xFFCC00 : 0x22DD55 end
    if k == "st_patricks" return (idx % 2 == 0) ? 0xFFDD22 : 0x55FF88 end
    if k == "easter" return (idx % 2 == 0) ? 0x66EEFF : 0xFFEE66 end
    if k == "mothers_day" return (idx % 2 == 0) ? 0xFF77BB : 0xFFDD66 end
    if k == "memorial_day" return (idx % 2 == 0) ? 0xFFFFFF : 0x4488FF end
    if k == "juneteenth" return (idx % 2 == 0) ? 0xFF3333 : 0x33DD55 end
    if k == "fathers_day" return (idx % 2 == 0) ? 0xFFCC22 : 0x55EEFF end
    if k == "july4" return (idx % 2 == 0) ? 0xFFFFFF : 0x4499FF end
    if k == "veterans_day" return (idx % 2 == 0) ? 0xFFFFFF : 0xFF4444 end
    if k == "thanksgiving" return (idx % 2 == 0) ? 0xFFCC33 : 0xFF5522 end
    return 0xFFFFFF
  end

  def messages_for(k)
    if k == "new_years"
      var y = year()
      return [
        "HAPPY NEW YEAR! CHEERS TO " + str(y) + "!",
        "POP THE CONFETTI! BEST YEAR YET!",
        "3... 2... 1... HAPPY NEW YEAR!"
      ]
    elif k == "mlk"
      return [
        "HONORING DR. MARTIN LUTHER KING JR.",
        "I HAVE A DREAM! PEACE, LOVE & JUSTICE.",
        "DARKNESS CANNOT DRIVE OUT DARKNESS; ONLY LIGHT CAN."
      ]
    elif k == "groundhog"
      return [
        "HAPPY GROUNDHOG DAY! SHADOW OR SPRING?",
        "PEEKING OUT OF THE BURROW! EARLY SPRING PLEASE!",
        "PUNXSUTAWNEY PHIL IS ON THE CLOCK!"
      ]
    elif k == "valentines"
      return [
        "HAPPY VALENTINE'S DAY! LOVE YOU ALL!",
        "SENDING PIXEL HEARTS & CHOCOLATE!",
        "ALL YOU NEED IS LOVE... AND GOOD SNACKS!"
      ]
    elif k == "mardi_gras"
      return [
        "LAISSEZ LES BONS TEMPS ROULER!",
        "HAPPY MARDI GRAS! PASS THE KING CAKE!",
        "PURPLE, GREEN & GOLD! THROW ME SOME BEADS!"
      ]
    elif k == "st_patricks"
      return [
        "HAPPY ST. PATRICK'S DAY! FEELING LUCKY!",
        "WEAR GREEN OR GET PINCHED!",
        "FOLLOW THE RAINBOW TO THE POT OF GOLD!"
      ]
    elif k == "easter"
      return [
        "HAPPY EASTER! TIME FOR THE EGG HUNT!",
        "HOPPY EASTER! DON'T EAT ALL THE JELLY BEANS!",
        "SPRING VIBES & BUNNY HOPS!"
      ]
    elif k == "mothers_day"
      return [
        "HAPPY MOTHER'S DAY BEKAH! YOU'RE THE BEST!",
        "THANK YOU FOR EVERYTHING MOM! WE LOVE YOU!",
        "FLOWERS, RELAXING & ZERO CHORES TODAY!"
      ]
    elif k == "memorial_day"
      return [
        "REMEMBERING & HONORING OUR HEROES.",
        "MEMORIAL DAY — LAND OF THE FREE, BECAUSE OF THE BRAVE."
      ]
    elif k == "juneteenth"
      return [
        "HAPPY JUNETEENTH! CELEBRATING FREEDOM DAY!",
        "HONORING HISTORY, LIBERTY & COMMUNITY!"
      ]
    elif k == "fathers_day"
      return [
        "HAPPY FATHER'S DAY GORDON! #1 DAD!",
        "DAD JOKE LOADING... PLEASE WAIT... HI WAIT, I'M DAD!",
        "BEST DAD EVER! TIME FOR DISC GOLF & POOL!"
      ]
    elif k == "july4"
      return [
        "HAPPY 4TH OF JULY! LET FREEDOM RING!",
        "FIREWORKS, POOL & SUMMER FUN! USA!",
        "RED, WHITE & BLUE ALL DAY LONG!"
      ]
    elif k == "veterans_day"
      return [
        "THANK YOU TO ALL WHO SERVED!",
        "HONORING OUR VETERANS TODAY & ALWAYS."
      ]
    elif k == "thanksgiving"
      return [
        "HAPPY THANKSGIVING! GOBBLE TIL YOU WOBBLE!",
        "GRATEFUL FOR FAMILY, FRIENDS & PUMPKIN PIE!",
        "PASS THE GRAVY & EXTRA STUFFING!"
      ]
    end
    return ["HAPPY HOLIDAYS!"]
  end

  def pick_message()
    var k = self.effective_key()
    var msgs = self.messages_for(k)
    self.current_text = msgs[self.show_count % size(msgs)]
    self.text_w = size(self.current_text) * 4
  end

  def on_show()
    self.start_ms = now_ms()
    self.burst_mode = false
    self.pick_message()
    self.show_count += 1
  end

  def duration()
    if self.burst_mode
      return 60000
    end
    var scroll_px = self.text_w + width()
    var scroll_ms = scroll_px * 52
    var total = 4400 + scroll_ms + 800
    if total < 12000 total = 12000 end
    if total > 24000 total = 24000 end
    return total
  end

  def on_button(btn)
    if btn == "select"
      self.burst_mode = true
      self.burst_start_ms = now_ms()
      self.burst_roll = ((now_ms() / 7) + self.show_count) % 12
      self.gh_shadow = (self.burst_roll % 2 == 0)
      return true
    elif btn == "left" || btn == "right"
      if self.burst_mode
        self.burst_mode = false
        self.start_ms = now_ms()
      else
        var msgs = self.messages_for(self.effective_key())
        var n = size(msgs)
        var step = (btn == "right") ? 1 : -1
        self.show_count = (self.show_count + step + n) % n
        self.pick_message()
        self.start_ms = now_ms() - 4400
      end
      return true
    end
    return false
  end

  def px(x, y, col)
    if x >= 0 && x < width() && y >= 0 && y < height()
      pixel(x, y, col)
    end
  end

  # ---------------- ICON ARTISTS (9x10 for 52x16 left panel) ----------------
  def draw_firework(cx, cy, t, col1, col2)
    var r = (t / 130) % 5
    if r == 0
      self.px(cx, cy, 0xFFFFFF)
    else
      var c = (r < 3) ? col1 : col2
      self.px(cx - r, cy, c)
      self.px(cx + r, cy, c)
      self.px(cx, cy - r, c)
      self.px(cx, cy + r, c)
      var d = (r * 2) / 3
      self.px(cx - d, cy - d, col2)
      self.px(cx + d, cy - d, col2)
      self.px(cx - d, cy + d, col2)
      self.px(cx + d, cy + d, col2)
    end
  end

  def draw_heart(ox, oy, t)
    var pulse = (t / 260) % 2
    var c = (pulse == 0) ? 0xFF2266 : 0xFF5599
    var hi = 0xFF99CC
    rect_fill(ox + 1, oy + 2, 3, 2, c)
    rect_fill(ox + 5, oy + 2, 3, 2, c)
    rect_fill(ox + 0, oy + 3, 9, 2, c)
    rect_fill(ox + 1, oy + 5, 7, 2, c)
    rect_fill(ox + 2, oy + 7, 5, 1, c)
    rect_fill(ox + 3, oy + 8, 3, 1, c)
    self.px(ox + 4, oy + 9, c)
    self.px(ox + 2, oy + 3, hi)
  end

  def draw_shamrock(ox, oy, t)
    var g1 = 0x22DD44
    var g2 = ((t / 240) % 2 == 0) ? 0x55FF77 : 0x11AA33
    rect_fill(ox + 3, oy + 1, 3, 3, g1)
    rect_fill(ox + 1, oy + 4, 3, 3, g2)
    rect_fill(ox + 5, oy + 4, 3, 3, g2)
    rect_fill(ox + 4, oy + 4, 1, 5, 0x118822)
    self.px(ox + 3, oy + 9, 0x118822)
  end

  def draw_flag(ox, oy, t)
    var wave = (t / 200) % 2
    for c: 0..8
      var dy = (((c + wave) % 3) == 0) ? 0 : 1
      for r: 0..6
        var col = (r % 2 == 0) ? 0xFF2222 : 0xFFFFFF
        if c < 4 && r < 4
          col = ((c + r) % 2 == 0) ? 0x2255FF : 0xFFFFFF
        end
        self.px(ox + c, oy + 1 + r + dy, col)
      end
    end
  end

  def draw_turkey(ox, oy, t)
    var feathers = [0xFF3322, 0xFF8800, 0xFFCC11, 0xCC4400, 0xFF6600]
    var ph = (t / 250) % 5
    # Fan feathers
    self.px(ox + 1, oy + 3, feathers[(0 + ph) % 5])
    self.px(ox + 2, oy + 2, feathers[(1 + ph) % 5])
    self.px(ox + 4, oy + 1, feathers[(2 + ph) % 5])
    self.px(ox + 6, oy + 2, feathers[(3 + ph) % 5])
    self.px(ox + 7, oy + 3, feathers[(4 + ph) % 5])
    # Body
    rect_fill(ox + 2, oy + 4, 5, 4, 0x884411)
    # Head & wattle
    rect_fill(ox + 3, oy + 3, 3, 2, 0xAA5522)
    self.px(ox + 4, oy + 5, 0xFF2222)
    self.px(ox + 4, oy + 4, 0xFFCC00)
    # Feet
    self.px(ox + 3, oy + 8, 0xFFAA00)
    self.px(ox + 5, oy + 8, 0xFFAA00)
  end

  def draw_groundhog(ox, oy, t)
    var peek = ((t / 450) % 2 == 0) ? 0 : 1
    # Burrow mound
    rect_fill(ox + 0, oy + 7, 9, 3, 0x553311)
    rect_fill(ox + 1, oy + 6, 7, 1, 0x774422)
    # Groundhog peeking up
    rect_fill(ox + 2, oy + 2 + peek, 5, 4, 0xAA7744)
    self.px(ox + 2, oy + 1 + peek, 0x885522)
    self.px(ox + 6, oy + 1 + peek, 0x885522)
    self.px(ox + 3, oy + 3 + peek, 0x111111)
    self.px(ox + 5, oy + 3 + peek, 0x111111)
    self.px(ox + 4, oy + 4 + peek, 0xFFCCAA)
  end

  def draw_bunny(ox, oy, t)
    var hop = ((t / 300) % 2 == 0) ? 0 : 1
    # Ears
    rect_fill(ox + 2, oy + 0 + hop, 2, 3, 0xFFFFFF)
    rect_fill(ox + 5, oy + 0 + hop, 2, 3, 0xFFFFFF)
    self.px(ox + 3, oy + 1 + hop, 0xFF99CC)
    self.px(ox + 5, oy + 1 + hop, 0xFF99CC)
    # Head & body
    rect_fill(ox + 2, oy + 3 + hop, 5, 5, 0xFFFFFF)
    self.px(ox + 3, oy + 4 + hop, 0x222222)
    self.px(ox + 5, oy + 4 + hop, 0x222222)
    self.px(ox + 4, oy + 5 + hop, 0xFF77AA)
    # Pastel eggs below
    self.px(ox + 1, oy + 8, 0x66EEFF)
    self.px(ox + 7, oy + 8, 0xFFEE55)
  end

  def draw_flower(ox, oy, t)
    var p = ((t / 300) % 2 == 0) ? 0xFF55BB : 0xDD44FF
    # Stem & leaves
    rect_fill(ox + 4, oy + 5, 1, 5, 0x22CC44)
    self.px(ox + 3, oy + 7, 0x22CC44)
    self.px(ox + 5, oy + 8, 0x22CC44)
    # Petals
    rect_fill(ox + 3, oy + 1, 3, 2, p)
    rect_fill(ox + 3, oy + 5, 3, 2, p)
    rect_fill(ox + 1, oy + 3, 2, 2, p)
    rect_fill(ox + 6, oy + 3, 2, 2, p)
    rect_fill(ox + 3, oy + 3, 3, 2, 0xFFEE33)
  end

  def draw_trophy(ox, oy, t)
    var g = ((t / 240) % 2 == 0) ? 0xFFCC22 : 0xFFEE55
    rect_fill(ox + 2, oy + 1, 5, 4, g)
    self.px(ox + 1, oy + 2, g)
    self.px(ox + 7, oy + 2, g)
    rect_fill(ox + 3, oy + 5, 3, 1, g)
    rect_fill(ox + 4, oy + 6, 1, 2, g)
    rect_fill(ox + 2, oy + 8, 5, 2, 0xCC8811)
  end

  def draw_mask(ox, oy, t)
    var p = 0xAA33FF
    var g = 0xFFCC00
    var gr = 0x22DD55
    rect_fill(ox + 1, oy + 3, 7, 4, p)
    self.px(ox + 0, oy + 4, g)
    self.px(ox + 8, oy + 4, g)
    # Eyes
    rect_fill(ox + 2, oy + 4, 2, 2, 0x000000)
    rect_fill(ox + 5, oy + 4, 2, 2, 0x000000)
    # Feathers on top
    var f = (t / 220) % 2
    self.px(ox + 4, oy + 1 + f, g)
    self.px(ox + 3, oy + 2, gr)
    self.px(ox + 5, oy + 2, gr)
  end

  def draw_dove(ox, oy, t)
    var flap = (t / 240) % 2
    var w = 0xFFFFFF
    var g = 0xFFCC44
    rect_fill(ox + 2, oy + 5, 5, 2, w)
    self.px(ox + 7, oy + 4, w)
    self.px(ox + 8, oy + 4, g)
    if flap == 0
      rect_fill(ox + 3, oy + 2, 2, 3, w)
      self.px(ox + 2, oy + 1, 0xAADDFF)
    else
      rect_fill(ox + 3, oy + 4, 3, 1, 0xAADDFF)
    end
    self.px(ox + 1, oy + 6, 0xAADDFF)
  end

  def draw_starburst(ox, oy, t)
    var cols = [0xFF2222, 0xFFCC22, 0x22CC44, 0xFFFFFF]
    var ph = (t / 180) % 4
    var cx = ox + 4
    var cy = oy + 5
    self.px(cx, cy, cols[ph])
    for r: 1..3
      var c = cols[(ph + r) % 4]
      self.px(cx - r, cy, c)
      self.px(cx + r, cy, c)
      self.px(cx, cy - r, c)
      self.px(cx, cy + r, c)
    end
  end

  def draw_icon_large(k, ox, oy, t)
    if k == "new_years"
      self.draw_firework(ox + 4, oy + 5, t, 0xFFDD33, 0x44EEFF)
    elif k == "july4"
      self.draw_firework(ox + 4, oy + 5, t, 0xFF2233, 0x4488FF)
    elif k == "valentines"
      self.draw_heart(ox, oy, t)
    elif k == "st_patricks"
      self.draw_shamrock(ox, oy, t)
    elif k == "memorial_day" || k == "veterans_day"
      self.draw_flag(ox, oy, t)
    elif k == "thanksgiving"
      self.draw_turkey(ox, oy, t)
    elif k == "groundhog"
      self.draw_groundhog(ox, oy, t)
    elif k == "easter"
      self.draw_bunny(ox, oy, t)
    elif k == "mothers_day"
      self.draw_flower(ox, oy, t)
    elif k == "fathers_day"
      self.draw_trophy(ox, oy, t)
    elif k == "mardi_gras"
      self.draw_mask(ox, oy, t)
    elif k == "mlk"
      self.draw_dove(ox, oy, t)
    elif k == "juneteenth"
      self.draw_starburst(ox, oy, t)
    else
      self.draw_firework(ox + 4, oy + 5, t, 0xFFDD33, 0xFF55BB)
    end
  end

  # Full-screen Phase 1 scene for 52x16
  def draw_scene_large(k, t)
    var c1 = self.header_color(k)
    var c2 = self.text_color(k, 0)
    var c3 = self.text_color(k, 1)

    if k == "new_years" || k == "july4"
      self.draw_firework(11, 7, t, c1, c2)
      self.draw_firework(26, 6, t + 260, c2, c3)
      self.draw_firework(41, 8, t + 520, c3, c1)
    else
      # Center primary icon + decorative flanking sparkles/motifs
      self.draw_icon_large(k, 21, 3, t)
      var pts = [[5,3],[11,11],[15,4],[36,4],[41,11],[46,3],[8,7],[44,7]]
      for i: 0..size(pts) - 1
        var ph = ((t / 220) + i) % 3
        var col = (ph == 0) ? c1 : ((ph == 1) ? c2 : c3)
        self.px(pts[i][0], pts[i][1], col)
      end
      # Subtle festive bottom shimmer bar
      for x: 0..51
        var c = (((x / 4) + (t / 150)) % 2 == 0) ? c1 : c2
        self.px(x, 15, c)
      end
    end
  end

  def draw_groundhog_burst(dt)
    var is_large = (width() >= 48 && height() >= 16)
    if dt < 1200
      if is_large
        self.draw_groundhog(1, 3, dt)
        rect_fill(12, 1, 1, 14, 0x262040)
        text(16, 6, "PEEKING...", 0xCC9955)
        text(16, 14, "SHADOW?", 0xFFEE55)
      else
        text(3, 6, "PEEKING", 0xCC9955)
      end
      return
    end

    var msg = self.gh_shadow ? "SHADOW! 6 MORE WEEKS OF WINTER!" : "NO SHADOW! EARLY SPRING IS HERE!"
    var col = self.gh_shadow ? 0x55CCFF : 0x55FF66
    var hdr = self.gh_shadow ? "SHADOW!" : "NO SHADOW!"
    var st = dt - 1200
    var mw = text_ink_width(msg)

    if is_large
      var hx = 13 + (39 - text_ink_width(hdr)) / 2
      if hx < 13 hx = 13 end
      text(hx, 6, hdr, self.gh_shadow ? 0xFFEE33 : 0x55FF66)
      var sx = 52 - (st / 48)
      text(sx, 14, msg, col)
      rect_fill(0, 0, 13, 16, 0x000000)
      self.draw_groundhog(1, 3, dt)
      if self.gh_shadow
        # Bright sun top-left + dark shadow cast on mound
        rect_fill(1, 0, 2, 2, 0xFFEE22)
        rect_fill(8, 10, 3, 2, 0x222233)
      else
        # Soft cloud top-left
        rect_fill(1, 1, 4, 2, 0x778899)
      end
      rect_fill(12, 1, 1, 14, 0x262040)
      if st >= (mw + width() + 8) * 48
        self.burst_mode = false
        self.start_ms = now_ms()
      end
    else
      var sx = 32 - (st / 52)
      text(sx, 6, msg, col)
      if st >= (mw + 36) * 52
        self.burst_mode = false
        self.start_ms = now_ms()
      end
    end
  end

  def select_intro_for(k)
    if k == "new_years" return ["3.. 2.. 1..", "CHEERS!"] end
    if k == "mlk" return ["MLK QUOTE", "LOADING..."] end
    if k == "valentines" return ["LOVE METER", "CHARGING!"] end
    if k == "mardi_gras" return ["KING CAKE", "SLICING..."] end
    if k == "st_patricks" return ["LUCK CHECK", "SPINNING!"] end
    if k == "easter" return ["EGG HUNT!", "SEARCHING"] end
    if k == "mothers_day" return ["MOM PERK", "UNLOCKING"] end
    if k == "memorial_day" return ["REMEMBER", "& HONOR"] end
    if k == "juneteenth" return ["FREEDOM", "DAY 1865"] end
    if k == "fathers_day" return ["DAD JOKE", "LOADING..."] end
    if k == "july4" return ["GRAND", "FINALE!"] end
    if k == "veterans_day" return ["SALUTE!", "THANK YOU"] end
    if k == "thanksgiving" return ["GOBBLE!", "THANKFUL"] end
    return ["CELEBRATE", "TIME!"]
  end

  def select_result_for(k, roll)
    if k == "new_years"
      var opts = [
        ["FORTUNE!", "YEAR OF EPIC TRAVEL & BIG ADVENTURES!"],
        ["CHEERS!", "BEST YEAR EVER LOADING... 100%!"],
        ["LUCKY YEAR!", "NEW YEAR, NEW MEMORIES & MORE PIXELS!"]
      ]
      return opts[roll % size(opts)]
    elif k == "mlk"
      var opts = [
        ["DREAM!", "THE TIME IS ALWAYS RIGHT TO DO WHAT IS RIGHT."],
        ["PEACE!", "FAITH IS TAKING THE FIRST STEP IN THE DARK."],
        ["LIGHT!", "LOVE IS THE GREATEST FORCE FOR GOOD."]
      ]
      return opts[roll % size(opts)]
    elif k == "valentines"
      var opts = [
        ["100% LOVE!", "100% PURE LOVE! EXTRA CHOCOLATE FOR YOU!"],
        ["BE MINE!", "YOU STOLE A PIZZA MY HEART! XOXO!"],
        ["SWEET!", "SENDING UNLIMITED HUGS & PIXEL HEARTS!"]
      ]
      return opts[roll % size(opts)]
    elif k == "mardi_gras"
      if roll % 2 == 0
        return ["BABY FOUND!", "YOU FOUND THE KING CAKE BABY! YOU BUY NEXT YEAR!"]
      else
        return ["KING CAKE!", "NO BABY THIS SLICE — JUST DELICIOUS KING CAKE!"]
      end
    elif k == "st_patricks"
      var opts = [
        ["JACKPOT!", "POT OF GOLD FOUND! 100% IRISH LUCK TODAY!"],
        ["4-LEAF!", "RARE FOUR-LEAF CLOVER! EXTRA LUCK UNLOCKED!"],
        ["LUCKY!", "LEPRECHAUN APPROVED — ZERO PINCHING ALLOWED!"]
      ]
      return opts[roll % size(opts)]
    elif k == "easter"
      var opts = [
        ["GOLD EGG!", "GOLDEN EGG FOUND! JACKPOT PRIZE INSIDE!"],
        ["CHOCOLATE!", "GIANT CHOCOLATE BUNNY FOUND IN THE BASKET!"],
        ["SWEET!", "JELLY BEAN BONANZA! HOPPY EASTER!"]
      ]
      return opts[roll % size(opts)]
    elif k == "mothers_day"
      var opts = [
        ["MOM PERK!", "BREAKFAST IN BED APPROVED! RELAX BEKAH!"],
        ["VIP MOM!", "ZERO CHORES ALL DAY — OFFICIAL MOM PASS!"],
        ["#1 MOM!", "WORLD'S BEST MOM AWARD! WE LOVE YOU!"]
      ]
      return opts[roll % size(opts)]
    elif k == "memorial_day"
      var opts = [
        ["HONOR", "REMEMBERING THOSE WHO GAVE EVERYTHING."],
        ["GRATEFUL", "LAND OF THE FREE, BECAUSE OF THE BRAVE."]
      ]
      return opts[roll % size(opts)]
    elif k == "juneteenth"
      var opts = [
        ["FREEDOM!", "JUNE 19, 1865 — CELEBRATING FREEDOM DAY!"],
        ["UNITY!", "HONORING LIBERTY, RESILIENCE & COMMUNITY!"]
      ]
      return opts[roll % size(opts)]
    elif k == "fathers_day"
      var opts = [
        ["DAD JOKE!", "WHY DON'T EGGS TELL JOKES? THEY'D CRACK UP!"],
        ["DAD JOKE!", "WHAT DO YOU CALL FAKE SPAGHETTI? AN IMPASTA!"],
        ["DAD JOKE!", "BOOK ON ANTI-GRAVITY: CAN'T PUT IT DOWN!"],
        ["DAD JOKE!", "SCARECROW WON AN AWARD: OUTSTANDING IN HIS FIELD!"]
      ]
      return opts[roll % size(opts)]
    elif k == "july4"
      return ["USA! USA!", "GRAND FINALE FIREWORKS! HAPPY 4TH OF JULY!"]
    elif k == "veterans_day"
      var opts = [
        ["THANK YOU", "THANK YOU TO ALL VETERANS FOR YOUR SERVICE!"],
        ["SALUTE!", "HONORING OUR HEROES TODAY & EVERY DAY!"]
      ]
      return opts[roll % size(opts)]
    elif k == "thanksgiving"
      var opts = [
        ["GOBBLE!", "TURKEY APPROVED! EXTRA PUMPKIN PIE FOR YOU!"],
        ["THANKFUL!", "SO GRATEFUL FOR THIS AWESOME FAMILY!"],
        ["FEAST!", "PASS THE GRAVY — POST-DINNER NAP MODE READY!"]
      ]
      return opts[roll % size(opts)]
    end
    return ["YAY!", "HAPPY HOLIDAYS!"]
  end

  def draw_burst(k)
    var dt = now_ms() - self.burst_start_ms
    if k == "groundhog"
      self.draw_groundhog_burst(dt)
      return
    end

    var is_large = (width() >= 48 && height() >= 16)
    var c1 = self.header_color(k)
    var c2 = self.text_color(k, 0)
    var c3 = self.text_color(k, 1)

    # Phase 1 (0..1.2s): holiday-specific intro / suspense animation
    if dt < 1200
      if k == "july4" || k == "new_years"
        self.draw_firework(11, 7, dt, c1, c2)
        self.draw_firework(26, 6, dt + 180, c2, c3)
        self.draw_firework(41, 8, dt + 360, c3, c1)
      elif is_large
        var intro = self.select_intro_for(k)
        self.draw_icon_large(k, 1, 3, dt * 2)
        rect_fill(12, 1, 1, 14, 0x262040)
        var x1 = 13 + (39 - text_ink_width(intro[0])) / 2
        var x2 = 13 + (39 - text_ink_width(intro[1])) / 2
        if x1 < 13 x1 = 13 end
        if x2 < 13 x2 = 13 end
        text(x1, 6, intro[0], c1)
        text(x2, 14, intro[1], c2)
      else
        var intro = self.select_intro_for(k)
        text(2, 6, intro[0], c1)
      end
      return
    end

    # Phase 2: reveal header + full-scroll result message
    var res = self.select_result_for(k, self.burst_roll)
    var hdr = res[0]
    var msg = res[1]
    var st = dt - 1200
    var mw = text_ink_width(msg)

    if is_large
      var hx = 13 + (39 - text_ink_width(hdr)) / 2
      if hx < 13 hx = 13 end
      text(hx, 6, hdr, c1)
      var sx = 52 - (st / 48)
      text(sx, 14, msg, c2)
      rect_fill(0, 0, 13, 16, 0x000000)
      self.draw_icon_large(k, 1, 3, dt)
      rect_fill(12, 1, 1, 14, 0x262040)
      if st >= (mw + width() + 8) * 48
        self.burst_mode = false
        self.start_ms = now_ms()
      end
    else
      var sx = 32 - (st / 52)
      text(sx, 6, msg, c2)
      if st >= (mw + 36) * 52
        self.burst_mode = false
        self.start_ms = now_ms()
      end
    end
  end

  def draw()
    clear()
    var is_large = (width() >= 48 && height() >= 16)
    var k = self.effective_key()

    if self.burst_mode
      self.draw_burst(k)
      return
    end

    var elapsed = now_ms() - self.start_ms

    # Phase 1: Full-screen holiday scene (4.4s)
    if elapsed < 4400
      if is_large
        self.draw_scene_large(k, elapsed)
      else
        var hdr = self.header_for(k)
        var hx = (32 - text_ink_width(hdr)) / 2
        if hx < 1 hx = 1 end
        text(hx, 6, hdr, self.header_color(k))
      end
      return
    end

    # Phase 2: Left icon + Right header & scrolling message
    var scroll_t = elapsed - 4400
    var scroll_done_ms = (self.text_w + width() + 16) * 52
    if scroll_t >= scroll_done_ms
      self.show_count += 1
      self.pick_message()
      self.start_ms = now_ms()
      return
    end

    if is_large
      var hdr = self.header_for(k)
      var hx = 13 + (39 - text_ink_width(hdr)) / 2
      if hx < 13 hx = 13 end
      text(hx, 6, hdr, self.header_color(k))

      var scroll_x = 52 - (scroll_t / 52)
      text(scroll_x, 14, self.current_text, self.text_color(k, self.show_count))

      rect_fill(0, 0, 13, 16, 0x000000)
      self.draw_icon_large(k, 1, 3, scroll_t)
      rect_fill(12, 1, 1, 14, 0x262040)
    else
      var scroll_x = 32 - (scroll_t / 52)
      text(scroll_x, 6, self.current_text, self.text_color(k, self.show_count))
    end
  end
end

return Holiday()
