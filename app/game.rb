LEVELS = [
  [
    [7,7,7,7,7,7,7,7,7,7,7,7,7,7],
    [7,6,6,3,1,1,1,1,6,6,6,6,6,7],
    [7,6,6,6,1,2,6,6,6,6,6,6,6,7],
    [7,5,2,3,2,3,6,1,1,1,6,6,6,7],
    [7,1,2,2,6,5,1,0,1,1,6,6,6,7],
    [7,1,3,6,6,6,6,1,6,6,6,6,6,7],
    [7,8,5,6,6,6,6,6,6,6,6,6,6,7],
    [7,7,7,7,7,7,7,7,7,7,7,7,7,7]
  ],
  [
    [7,7,7,7,7,7,7,7,7,7,7,7,7,7],
    [7,6,6,3,1,1,1,1,1,2,2,1,1,7],
    [7,6,6,2,1,2,6,6,6,3,3,1,1,7],
    [7,5,2,3,2,3,6,1,6,2,6,1,1,7],
    [7,1,2,2,6,5,1,1,6,1,4,1,1,7],
    [7,1,3,6,6,6,6,6,6,6,6,1,1,7],
    [7,1,2,1,4,6,2,1,3,1,8,6,0,7],
    [7,7,7,7,7,7,7,7,7,7,7,7,7,7]
  ]
]

SOUND_EFFECTS = ["assets/wood1.ogg", "assets/wood2.ogg"]

class Game
  attr_gtk

  def initialize
    @game_state = :menu
  end

  def tick
    if Kernel.tick_count == 0
      args.audio[:bg_music] = { input: "assets/music.ogg", looping: true, gain: 0.5 }
    end
    if @game_state == :menu
      render_start_screen
      if button((1280 / 2) - 100, 300, 200, 50, "Start Game")
        @game_state = :playing
        args.state.current_level = 0
        spawn_player(args.state.current_level)
      end
      return
    end

    if @game_state == :completed
      render_game_complete_screen
      if button((1280 / 2) - 125, 200, 250, 50, "Play Again")
        @game_state = :playing
        args.state.current_level = 0
        args.state.die_state = {top: 1, front: 2, back: 5, left: 3, right: 4, bottom: 6}
        args.state.pos = { x: 0, y: 0 }
        spawn_player(args.state.current_level)
      end
      return
    end

    args.outputs.background_color = [0, 64 + Math.sin(((args.state.tick_count / 6 % 128) / 128.0 * Math::PI)) * 128, 128 + Math.sin(((args.state.tick_count / 8 % 64) / 64.0 * Math::PI)) * 64]
    args.state.die_state ||= {top: 1, front: 2, back: 5, left: 3, right: 4, bottom: 6}
    args.state.pos ||= { x: 0, y: 0 }
    args.state.scale ||= 64

    if inputs.keyboard.key_down.up
      if move_forward
        roll_forward(args.state.die_state)
      end
    end
    if inputs.keyboard.key_down.down
      if move_backward
        roll_backward(args.state.die_state)
      end
    end
    if inputs.keyboard.key_down.left
      if move_left
        turn_left(args.state.die_state)
      end
    end
    if inputs.keyboard.key_down.right
      if move_right
        turn_right(args.state.die_state)
      end
    end

    if LEVELS[args.state.current_level].reverse[args.state.pos.y][args.state.pos.x] == 8
      args.outputs.sounds << {
        input: "assets/wood3.ogg",
        gain: 0.5
      }
      if args.state.current_level + 1 >= LEVELS.size
        @game_state = :completed
      else
        args.state.current_level += 1
        spawn_player(args.state.current_level)
      end
    end

    render_level(args.state.current_level)

    draw_dice(args.state.pos.x * args.state.scale, args.state.pos.y * args.state.scale, args.state.die_state[:top], 255)
    draw_dice(16 * args.state.scale, (8 * args.state.scale).from_top, args.state.die_state[:left], 75)
    draw_dice(18 * args.state.scale, (8 * args.state.scale).from_top, args.state.die_state[:right], 75)
    draw_dice(17 * args.state.scale, (7 * args.state.scale).from_top, args.state.die_state[:front], 75)
    draw_dice(17 * args.state.scale, (9 * args.state.scale).from_top, args.state.die_state[:back], 75)
    draw_dice(17 * args.state.scale, (10 * args.state.scale).from_top, args.state.die_state[:bottom], 75)
    draw_dice(17 * args.state.scale, (8 * args.state.scale).from_top, args.state.die_state[:top], 255)

    if button(50, 75.from_top, 200, 50, "restart")
      spawn_player(args.state.current_level)
    end
  end

  def render_start_screen
    args.outputs.background_color = [0, 64 + Math.sin(((args.state.tick_count / 6 % 128) / 128.0 * Math::PI)) * 128, 128 + Math.sin(((args.state.tick_count / 8 % 64) / 64.0 * Math::PI)) * 64]
    args.outputs.labels << {
      text: "Welcome to Dice Roller Game!",
      x: 1280 / 2,
      y: 500,
      alignment_enum: 1,
      r: 255, g: 255, b: 255, a: 255,
      size_enum: 10
    }
    args.outputs.labels << {
      text: "Use arrow keys to move and roll the die. Reach the goal to advance levels.",
      x: 1280 / 2,
      y: 450,
      alignment_enum: 1,
      r: 255, g: 255, b: 255, a: 255,
      size_enum: 3
    }

    args.outputs.labels << {
      text: "You can only move on dice you're greater or equal to.",
      x: 1280 / 2,
      y: 420,
      alignment_enum: 1,
      r: 255, g: 255, b: 255, a: 255,
      size_enum: 3
    }

    args.outputs.labels << {
      text: "You can only move on dice you're greater or equal to.",
      x: 1280 / 2,
      y: 0,
      alignment_enum: 1,
      r: 255, g: 255, b: 255, a: 255,
      size_enum: 3
    }
  end

  def render_game_complete_screen
    args.outputs.background_color = [0, 128, 64]
    args.outputs.labels << {
      text: "Congratulations!",
      x: 1280 / 2,
      y: 500,
      alignment_enum: 1,
      r: 255, g: 255, b: 255, a: 255,
      size_enum: 10
    }
    args.outputs.labels << {
      text: "You have completed all levels!",
      x: 1280 / 2,
      y: 450,
      alignment_enum: 1,
      r: 255, g: 255, b: 255, a: 255,
      size_enum: 5
    }
  end

  def button(x, y, w, h, text)
    tw, th = gtk.calcstringbox(text)
    args.outputs.borders << {
      x: x, y: y,
      w: w, h: h,
      r: 255,
      g: 255,
      b: 255,
      a: 255
    }

    if args.inputs.mouse.inside_rect?([x, y, w, h])
      args.outputs.solids << {
        x: x, y: y,
        w: w, h: h,
        r: 12,
        g: 43,
        b: 128,
        a: 128
      }

      if args.inputs.mouse.click
        click_sound
        return true
      end
    else
      args.outputs.solids << {
        x: x, y: y,
        w: w, h: h,
        r: 255,
        g: 255,
        b: 255,
        a: 128
      }
    end


    args.outputs.labels << {
      text: text,
      x: x + (w / 2) - (tw / 2),
      y: y + (h / 2) + (th / 2),
      w: w,
      h: h,
      vertical_alignment_enum: 2,
      r: 255,
      g: 255,
      b: 255,
      a: 255
    }

    false
  end

  def draw_dice(x, y, value, alpha = 255)
    args.outputs.sprites << {
      x: x, y: y,
      w: args.state.scale, h: args.state.scale,
      path: "assets/die.png",
      tile_x: (value - 1) * 16,
      tile_y: 16,
      tile_w: 16,
      tile_h: 16,
      a: alpha
    }
  end

  def check_level(x,y)
    value = LEVELS[args.state.current_level].reverse[y][x]
    value <= args.state.die_state[:top] || value == 8
  end

  def spawn_player(level)
    data = LEVELS[level]

    data.reverse.each_with_index do |arr, y|
      arr.each_with_index do |value, x|
        if value == 0
          args.state.pos.x = x
          args.state.pos.y = y
        end
      end
    end
  end

  def render_level(level)
    data = LEVELS[level]

    data.reverse.each_with_index do |arr, y|
      arr.each_with_index do |value, x|
        tile_x = (value - 1) * 16
        tile_y = value > args.state.die_state[:top] ? 32 : 0
        if value == 7
          tile_x = 32
          tile_y = 16 * 12
        end

        if value == 8
          tile_x = 32
          tile_y = 16 * 13
        end

        alpha = value == 7 ? 128 : 255
        args.outputs.sprites << {
          x: x * args.state.scale, y: y * args.state.scale,
          w: args.state.scale, h: args.state.scale,
          path: "assets/die.png",
          tile_x: tile_x,
          tile_y: tile_y,
          tile_w: 16,
          tile_h: 16,
          a: alpha
        }
      end
    end
  end

  def click_sound
    args.outputs.sounds << {
      input: "assets/click.ogg",
      gain: 0.5
    }
  end

  def sound_effect
    args.outputs.sounds << {
      input: SOUND_EFFECTS.sample,
      gain: 0.5
    }
  end

  def move_forward
    if check_level(args.state.pos.x, args.state.pos.y + 1)
      sound_effect
      args.state.pos.y += 1
      return true
    end
    false
  end

  def move_backward
    if check_level(args.state.pos.x, args.state.pos.y - 1)
      sound_effect
      args.state.pos.y -= 1
      return true
    end
    false
  end

  def move_left
    if check_level(args.state.pos.x - 1, args.state.pos.y)
      sound_effect
      args.state.pos.x -= 1
      return true
    end
    false
  end

  def move_right
    if check_level(args.state.pos.x + 1, args.state.pos.y)
      sound_effect
      args.state.pos.x += 1
      return true
    end
    false
  end

  def roll_forward(state)
    temp = state[:top]
    state[:top] = state[:back]
    state[:back] = state[:bottom]
    state[:bottom] = state[:front]
    state[:front] = temp
  end

  def roll_backward(state)
    roll_forward(state)
    roll_forward(state)
    roll_forward(state)
  end

  def turn_right(state)
    temp = state[:top]
    state[:top] = state[:right]
    state[:right] = state[:bottom]
    state[:bottom] = state[:left]
    state[:left] = temp
  end

  def turn_left(state)
    turn_right(state)
    turn_right(state)
    turn_right(state)
  end


end
