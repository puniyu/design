import { useState, type ComponentPropsWithRef, type ReactNode } from 'react'
import { PDialog } from '../Dialog/Dialog'
import { useI18n } from '../i18n'

type ImageProps = ComponentPropsWithRef<'span'> & {
  src: string
  alt: string
  preview?: boolean
  fallback?: ReactNode
}

export function PImage(props: ImageProps) {
  return <ImageContent key={props.src} {...props} />
}

function ImageContent({ src, alt, preview, fallback, className = '', ...props }: ImageProps) {
  const { t } = useI18n()
  const [failed, setFailed] = useState(false)
  const [open, setOpen] = useState(false)
  if (open && (!preview || failed)) setOpen(false)
  const image = <img src={src} alt={alt} onError={() => setFailed(true)} />
  return (
    <span {...props} className={('p-image ' + className).trim()}>
      {!src || failed ? <span role="status">{fallback ?? (alt ? t('image.failedAlt', { alt }) : t('image.failed'))}</span> : preview ? (
        <button type="button" aria-haspopup="dialog" aria-label={alt ? t('image.previewAlt', { alt }) : t('image.preview')} onClick={() => setOpen(true)}>
          {image}
        </button>
      ) : image}
      {preview && <PDialog open={open} onOpenChange={setOpen} className="p-image__dialog" title={alt || t('image.preview')}>
        {open && image}
      </PDialog>}
    </span>
  )
}
