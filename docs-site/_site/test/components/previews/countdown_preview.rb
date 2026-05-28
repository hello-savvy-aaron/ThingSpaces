# @label Countdown Timer
# @display bg_color "#1f2937"
class CountdownPreview < Lookbook::Preview
  # @label Default Countdown
  # @display wrapper_class "p-6"
  def default
    render inline: <<~HTML
      <div data-controller="countdown" class="grid grid-flow-col gap-5 text-center auto-cols-max">
        <div class="flex flex-col p-2 bg-neutral rounded-box text-neutral-content">
          <span class="countdown font-mono text-5xl">
            <span data-countdown-target="days" style="--value:15;"></span>
          </span>
          days
        </div>
        <div class="flex flex-col p-2 bg-neutral rounded-box text-neutral-content">
          <span class="countdown font-mono text-5xl">
            <span data-countdown-target="hours" style="--value:10;"></span>
          </span>
          hours
        </div>
        <div class="flex flex-col p-2 bg-neutral rounded-box text-neutral-content">
          <span class="countdown font-mono text-5xl">
            <span data-countdown-target="minutes" style="--value:24;"></span>
          </span>
          min
        </div>
        <div class="flex flex-col p-2 bg-neutral rounded-box text-neutral-content">
          <span class="countdown font-mono text-5xl">
            <span data-countdown-target="seconds" style="--value:37;"></span>
          </span>
          sec
        </div>
      </div>
    HTML
  end
end
