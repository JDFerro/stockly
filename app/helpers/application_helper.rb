module ApplicationHelper
  MOVEMENT_LABELS = {
    "receipt" => "Receipt", "issue" => "Issue",
    "adjustment_increase" => "Adjustment (+)", "adjustment_decrease" => "Adjustment (−)"
  }.freeze

  def money(value) = number_to_currency(value)

  def movement_label(type) = MOVEMENT_LABELS.fetch(type, type.to_s.humanize)

  def movement_direction(type) = Stock::Effect::SIGNS.fetch(type).positive? ? "in" : "out"

  def stock_tone(quantity)
    return "danger" if quantity <= 0
    quantity <= 5 ? "warn" : "ok"
  end

  def nav_link(label, path, icon)
    active = current_page?(path) || (path != root_path && request.path.start_with?(path))
    link_to path, class: ["nav__link", ("is-active" if active)] do
      safe_join([tag.span(icon, class: "nav__icon", "aria-hidden": true), tag.span(label)])
    end
  end

  # Short, non-sequential-looking reference shown in the UI; the full UUID is what the URL carries.
  def short_id(uuid) = uuid.to_s.split("-").first
end
