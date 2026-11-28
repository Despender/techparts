// [ГЕНЕРОВАНО] importmap-rails; [ВЛАСНЕ] — розрахунок доставки при оформленні та маска полів картки
import "@hotwired/turbo-rails"

const formatPrice = (value) => `${Math.round(value).toLocaleString("uk-UA")} ₴`

// Оформлення замовлення: вартість доставки й підсумок змінюються одразу при виборі способу доставки
function setupCheckout() {
  const root = document.querySelector("[data-checkout]")
  if (!root) return

  const itemsTotal = parseFloat(root.dataset.itemsTotal)
  const price = parseFloat(root.dataset.deliveryPrice)
  const freeFrom = parseFloat(root.dataset.freeFrom)

  const update = () => {
    const type = root.querySelector("input[name='order[delivery_type]']:checked")?.value
    const cost = type === "nova_poshta" && itemsTotal < freeFrom ? price : 0
    root.querySelector("[data-delivery-cost]").textContent = cost === 0 ? "безкоштовно" : formatPrice(cost)
    root.querySelector("[data-order-total]").textContent = formatPrice(itemsTotal + cost)
    root.querySelectorAll("[data-np-only]").forEach((el) => { el.hidden = type !== "nova_poshta" })
  }

  root.addEventListener("change", update)
  update()
}

// Форма картки: групи по 4 цифри, ММ/РР, попередній перегляд номера та платіжної системи
function setupCardForm() {
  const form = document.querySelector("[data-card-form]")
  if (!form) return

  const number = form.querySelector("[data-card-number]")
  const expiry = form.querySelector("[data-card-expiry]")
  const preview = form.querySelector("[data-card-preview]")
  const brand = form.querySelector("[data-card-brand]")

  number.addEventListener("input", () => {
    const digits = number.value.replace(/\D/g, "").slice(0, 19)
    number.value = digits.replace(/(\d{4})(?=\d)/g, "$1 ")
    preview.textContent = digits ? number.value.padEnd(19, "•") : "•••• •••• •••• ••••"
    brand.textContent = /^4/.test(digits) ? "Visa" : /^(5[1-5]|2[2-7])/.test(digits) ? "Mastercard" : "Visa / Mastercard"
  })

  expiry.addEventListener("input", () => {
    const digits = expiry.value.replace(/\D/g, "").slice(0, 4)
    expiry.value = digits.length > 2 ? `${digits.slice(0, 2)}/${digits.slice(2)}` : digits
  })
}

document.addEventListener("turbo:load", () => {
  setupCheckout()
  setupCardForm()
})
