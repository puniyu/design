interface Catalog {
  readonly [key: string]: string | Catalog
}

declare const messages: Catalog
export default messages
