import {createContext,useContext,useEffect,useState,useCallback} from 'react';
import {supabase,configured,configError} from '../lib/supabase.js';
import {products as localProducts} from '../data/products.js';
import {fromRemote,errorMessage} from '../lib/orderData.js';
const Context=createContext(null);
export const useAppData=()=>useContext(Context);
export default function AppData({children}){
 const [session,setSession]=useState(null),[authLoading,setAuthLoading]=useState(true),[authError,setAuthError]=useState('');
 const [products,setProducts]=useState(configured?[]:localProducts),[branches,setBranches]=useState([]),[loading,setLoading]=useState(configured),[error,setError]=useState(configError);
 const reload=useCallback(async()=>{
  if(!supabase){setLoading(false);return;}setLoading(true);setError('');
  try{const [p,b]=await Promise.all([supabase.from('productos').select('*').order('id'),supabase.from('sucursales').select('*').order('id')]);if(p.error)throw p.error;if(b.error)throw b.error;if(!p.data?.length||!b.data?.length)throw new Error('El catálogo remoto está vacío. Falta aplicar la migración de datos iniciales.');setProducts(p.data.map(fromRemote));setBranches(b.data);}catch(e){setProducts([]);setBranches([]);setError(errorMessage(e));}finally{setLoading(false);}
 },[]);
 useEffect(()=>{reload();},[reload]);
 useEffect(()=>{
  if(!supabase){setAuthLoading(false);return;}let live=true;
  supabase.auth.getSession().then(({data,error})=>{if(live){setSession(data.session);setAuthError(error?errorMessage(error):'');setAuthLoading(false);}}).catch(e=>{if(live){setAuthError(errorMessage(e));setAuthLoading(false);}});
  const {data}=supabase.auth.onAuthStateChange((_event,next)=>{setSession(next);setAuthLoading(false);});
  return()=>{live=false;data.subscription.unsubscribe();};
 },[]);
 return <Context.Provider value={{session,authLoading,authError,products,branches,loading,error,reload,configured:!!supabase}}>{children}</Context.Provider>;
}
