const filter = document.getElementById("handle-filter");
if (filter) {
  const table = document.getElementById("standings");
  const rows = [...table.tBodies[0].rows];
  const buttons = [...table.querySelectorAll("[data-sort]")];
  const url = new URL(location.href);
  filter.value = url.searchParams.get("q") || "";

  function applyFilter() {
    const query = filter.value.trim().toLowerCase().replace(/^@/, "");
    for (const row of rows) row.hidden = !row.dataset.handle.includes(query);
    document.getElementById("empty-players").hidden = rows.some(row => !row.hidden);
    if (query) url.searchParams.set("q", query);
    else url.searchParams.delete("q");
    history.replaceState(null, "", url);
    for (const link of document.querySelectorAll(".windows a")) {
      const target = new URL(link.href);
      target.search = url.search;
      link.href = target;
    }
  }

  for (const button of buttons) {
    button.addEventListener("click", () => {
      const index = Number(button.dataset.sort);
      const th = button.closest("th");
      const previous = th.getAttribute("aria-sort");
      const ascending = previous ? previous === "descending" : index < 2;
      for (const header of table.tHead.rows[0].cells) header.removeAttribute("aria-sort");
      th.setAttribute("aria-sort", ascending ? "ascending" : "descending");
      rows.sort((a, b) => {
        const difference = index === 1 ? a.dataset.handle.localeCompare(b.dataset.handle) :
          Number(a.cells[index].textContent) - Number(b.cells[index].textContent);
        return (ascending ? difference : -difference) || Number(a.cells[0].textContent) - Number(b.cells[0].textContent);
      });
      table.tBodies[0].append(...rows);
    });
  }
  filter.addEventListener("input", applyFilter);
  applyFilter();
}

const copy = document.getElementById("copy-prompt");
if (copy) {
  copy.addEventListener("click", async () => {
    const prompt = document.getElementById("agent-prompt");
    try {
      await navigator.clipboard.writeText(prompt.textContent);
      document.getElementById("copy-status").textContent = "Copied";
    } catch {
      const range = document.createRange();
      range.selectNodeContents(prompt);
      const selection = getSelection();
      selection.removeAllRanges();
      selection.addRange(range);
      document.getElementById("copy-status").textContent = "Text selected. Copy to clipboard.";
    }
  });
}
