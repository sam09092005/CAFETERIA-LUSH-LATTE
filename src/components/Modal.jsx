import {useEffect,useRef} from 'react';
export default function Modal({children,onClose,label}){
 const ref=useRef(null);
 useEffect(()=>{const d=ref.current;d.showModal();return()=>{if(d.open)d.close();};},[]);
 return <dialog ref={ref} aria-labelledby={label} onCancel={e=>{e.preventDefault();onClose();}} className="m-auto max-h-[90dvh] overflow-auto rounded-2xl p-0 bg-surface backdrop:bg-primary/60">{children}</dialog>;
}
