() => {
  const cards = [...document.querySelectorAll('article[data-job-id]')];
  const items = cards.map(card => {
    const id = card.getAttribute('data-job-id');
    return {
      id: `seek-${id}`,
      seekUrl: `${location.origin}/job/${id}`,
      title: card.getAttribute('aria-label'),
      searchCardText: card.innerText,
      discoveryUrl: location.href,
      discoveredAt: new Date().toISOString(),
      count: null,
      detailVerified: false,
    };
  });
  return {
    schemaVersion: 1,
    searchUrl: location.href,
    heading: document.querySelector('h1')?.textContent?.trim() || null,
    nextPage: [...document.querySelectorAll('a')]
      .find(a => a.textContent.trim() === 'Next')?.href || null,
    items: [...new Map(items.map(x => [x.id, x])).values()],
  };
}
