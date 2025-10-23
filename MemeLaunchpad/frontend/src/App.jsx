import React, { useEffect, useState } from 'react';
import { ethers } from 'ethers';

export default function App() {
  const [account, setAccount] = useState(null);
  const [price, setPrice] = useState('0.001');

  useEffect(()=>{
    if(window.ethereum){
      window.ethereum.request({ method: 'eth_requestAccounts' }).then(accs => setAccount(accs[0]));
    }
  },[]);

  async function buy() {
    if(!account) return alert('Connect wallet');
    const provider = new ethers.BrowserProvider(window.ethereum);
    const signer = await provider.getSigner();
    const launchpadAddress = window.launchpadAddress || '0xYourLaunchpadAddress';
    const tx = await signer.sendTransaction({ to: launchpadAddress, value: ethers.parseEther(price) });
    alert('Sent tx: '+tx.hash);
  }

  return (
    <div style={{fontFamily:'Inter, sans-serif', padding:40}}>
      <h1>MemeLaunchpad</h1>
      <p>Connect wallet and participate in the MEME presale.</p>
      <div>
        <label>Amount (ETH): </label>
        <input value={price} onChange={e=>setPrice(e.target.value)} />
        <button onClick={buy}>Buy MEME</button>
      </div>
      <div style={{marginTop:20}}>
        <p>Connected: {account || 'no'}</p>
      </div>
    </div>
  );
}
