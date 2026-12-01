const getParentResourceName = (): string =>
  (window as unknown as { GetParentResourceName?: () => string }).GetParentResourceName?.() ?? 'npk-adventcalendar'

export const isBrowser = (): boolean =>
  !(window as unknown as { GetParentResourceName?: () => string }).GetParentResourceName

export async function fetchNui<T = unknown>(
  action: string,
  data: Record<string, unknown> = {},
): Promise<T | null> {
  try {
    const res = await fetch(`https://${getParentResourceName()}/${action}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json; charset=UTF-8' },
      body: JSON.stringify(data),
    })
    return (await res.json()) as T
  } catch {
    return null
  }
}
