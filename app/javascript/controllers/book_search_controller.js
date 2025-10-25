import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["query", "results", "error", "searchButton", "manualForm", "title", "author"]
  static values = {
    searchUrl: String
  }

  connect() {
    this.searchInProgress = false
  }

  toggleManual() {
    this.manualFormTarget.classList.toggle("hidden")
  }

  async search(event) {
    event.preventDefault()
    
    const query = this.queryTarget.value.trim()
    if (!query) {
      this.showError("Please enter a search term")
      return
    }

    this.searchInProgress = true
    this.searchButtonTarget.disabled = true
    this.searchButtonTarget.textContent = "Searching..."
    this.hideError()
    this.resultsTarget.innerHTML = ""

    try {
      const response = await fetch(this.searchUrlValue, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "X-CSRF-Token": this.csrfToken
        },
        body: JSON.stringify({ query })
      })

      const data = await response.json()

      if (!response.ok || data.error) {
        this.showError(data.error || "Search failed. Please try again.")
        return
      }

      this.displayResults(data)
    } catch (error) {
      this.showError("An error occurred while searching. Please try again.")
      console.error("Search error:", error)
    } finally {
      this.searchInProgress = false
      this.searchButtonTarget.disabled = false
      this.searchButtonTarget.textContent = "Search"
    }
  }

  displayResults(data) {
    // LibraryThing API returns results nested in response object
    const response = data.response || data
    const resultlist = response.resultlist || []
    
    if (!resultlist || resultlist.length === 0) {
      this.resultsTarget.innerHTML = `
        <p class="no-results">No results found. Try a different search or <a href="#" data-action="click->book-search#toggleManual">enter book details manually</a>.</p>
      `
      return
    }

    const table = document.createElement("table")
    table.className = "search-results-table"
    table.innerHTML = `
      <thead>
        <tr>
          <th>Rank</th>
          <th>Title</th>
          <th>Work ID</th>
          <th>ISBNs</th>
          <th>Action</th>
        </tr>
      </thead>
      <tbody>
        ${resultlist.map(result => this.createResultRow(result)).join("")}
      </tbody>
    `
    
    this.resultsTarget.innerHTML = ""
    this.resultsTarget.appendChild(table)

    const resultInfo = document.createElement("p")
    resultInfo.className = "result-info"
    resultInfo.textContent = `Showing ${resultlist.length} of ${response.results || resultlist.length} results`
    this.resultsTarget.insertBefore(resultInfo, table)
  }

  createResultRow(result) {
    const title = result.title || "Unknown Title"
    const isbns = result.isbns ? result.isbns.slice(0, 3).join(", ") : "N/A"
    const moreIsbns = result.isbns && result.isbns.length > 3 ? `... (+${result.isbns.length - 3} more)` : ""
    
    return `
      <tr>
        <td>${result.rank}</td>
        <td>${this.escapeHtml(title)}</td>
        <td>${result.work_id || "N/A"}</td>
        <td class="isbn-cell">
          <span class="isbn-list">${this.escapeHtml(isbns)}</span>
          ${moreIsbns ? `<span class="isbn-more">${moreIsbns}</span>` : ""}
        </td>
        <td>
          <button 
            type="button" 
            class="btn btn-sm btn-select"
            data-action="click->book-search#selectBook"
            data-book='${this.escapeHtml(JSON.stringify(result))}'
          >
            Select
          </button>
        </td>
      </tr>
    `
  }

  selectBook(event) {
    const bookData = JSON.parse(event.target.dataset.book)
    
    // Populate the title field
    if (this.hasTitleTarget && bookData.title) {
      this.titleTarget.value = bookData.title
    }

    // Show the manual form if it's hidden
    if (this.hasManualFormTarget && this.manualFormTarget.classList.contains("hidden")) {
      this.manualFormTarget.classList.remove("hidden")
    }

    // Scroll to the form
    this.manualFormTarget.scrollIntoView({ behavior: "smooth", block: "start" })
    
    // Focus on the author field since title is already populated
    if (this.hasAuthorTarget) {
      setTimeout(() => {
        this.authorTarget.focus()
      }, 300)
    }
  }

  showError(message) {
    if (this.hasErrorTarget) {
      this.errorTarget.textContent = message
      this.errorTarget.classList.remove("hidden")
    }
  }

  hideError() {
    if (this.hasErrorTarget) {
      this.errorTarget.classList.add("hidden")
    }
  }

  escapeHtml(text) {
    const div = document.createElement("div")
    div.textContent = text
    return div.innerHTML
  }

  get csrfToken() {
    return document.querySelector("[name='csrf-token']").content
  }
}
