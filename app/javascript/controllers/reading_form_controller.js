import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["valueAbs", "valueRel"]

  connect() {
    this.toggleFields()
  }

  toggleFields() {
    const absHasValue = this.valueAbsTarget.value !== ""
    const relHasValue = this.valueRelTarget.value !== ""

    if (absHasValue) {
      this.valueRelTarget.disabled = true
      this.valueRelTarget.classList.add("bg-gray-100")
    } else if (relHasValue) {
      this.valueAbsTarget.disabled = true
      this.valueAbsTarget.classList.add("bg-gray-100")
    } else {
      this.valueAbsTarget.disabled = false
      this.valueRelTarget.disabled = false
      this.valueAbsTarget.classList.remove("bg-gray-100")
      this.valueRelTarget.classList.remove("bg-gray-100")
    }
  }
}
