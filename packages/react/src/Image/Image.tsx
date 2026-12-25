import { useState, type ComponentPropsWithRef, type ReactNode } from 'react'
import { PDialog } from '../Dialog/Dialog'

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
  const [failed, setFailed] = useState(false)
  const [open, setOpen] = useState(false)
  if (open && (!preview || failed)) setOpen(false)
  const image = <img src={src} alt={alt} onError={() => setFailed(true)} />
  return (
    <span {...props} className={('p-image ' + className).trim()}>
      {!src || failed ? <span role="status">{fallback ?? `${alt} 图片加载失败`}</span> : preview ? (
        <button type="button" aria-haspopup="dialog" aria-label={`预览图片 ${alt}`} onClick={() => setOpen(true)}>
          {image}
        </button>
      ) : image}
      {preview && <PDialog open={open} onOpenChange={setOpen} className="p-image__dialog" title={alt || '图片预览'}>
        {open && image}
      </PDialog>}
    </span>
  )
}
