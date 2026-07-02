module ApplicationHelper
  include Pagy::Frontend

  def page_title(title = nil)
    base = "Bazaar"
    title.present? ? "#{title} · #{base}" : base
  end

  def money(money_or_cents, currency = "JPY")
    m = money_or_cents.is_a?(Money) ? money_or_cents : Money.new(money_or_cents.to_i, currency)
    m.format(symbol: true, no_cents_if_whole: true)
  end

  def rating_stars(value)
    full = value.to_f.round
    ("★" * full) + ("☆" * (5 - full))
  end

  def input_class
    "mt-1 w-full rounded-lg border border-slate-300 px-3 py-2 text-sm " \
      "focus:border-indigo-500 focus:outline-none focus:ring-2 focus:ring-indigo-200"
  end

  def nav_link(label, path)
    active = current_page?(path) || (path != "/" && request.path.start_with?(path))
    state  = active ? "bg-slate-800 text-white" : "text-slate-300 hover:bg-slate-800 hover:text-white"
    link_to label, path, class: "block rounded px-3 py-2 #{state}"
  end

  def flash_class(level)
    {
      "notice" => "bg-emerald-50 text-emerald-800 border-emerald-200",
      "alert"  => "bg-rose-50 text-rose-800 border-rose-200",
      "error"  => "bg-rose-50 text-rose-800 border-rose-200"
    }.fetch(level.to_s, "bg-slate-50 text-slate-800 border-slate-200")
  end
end
