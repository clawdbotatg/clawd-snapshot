"use client";

import type { NextPage } from "next";
import { formatUnits } from "viem";
import { useScaffoldReadContract, useScaffoldEventHistory } from "~~/hooks/scaffold-eth";

const formatClawd = (v: bigint | undefined): string => {
  if (!v) return "0";
  const n = parseFloat(formatUnits(v, 18));
  if (n >= 1_000_000) return `${(n / 1_000_000).toFixed(2)}M`;
  if (n >= 1_000) return `${(n / 1_000).toFixed(1)}K`;
  return n.toFixed(0);
};

const Home: NextPage = () => {
  const { data: totalBurned } = useScaffoldReadContract({ contractName: "CLAWDSnapshot", functionName: "totalBurned" });
  const { data: totalRecords } = useScaffoldReadContract({ contractName: "CLAWDSnapshot", functionName: "totalRecords" });
  const { data: nextId } = useScaffoldReadContract({ contractName: "CLAWDSnapshot", functionName: "nextSnapshotId" });

  const { data: snapEvents } = useScaffoldEventHistory({
    contractName: "CLAWDSnapshot", eventName: "SnapshotTaken", fromBlock: 0n, watch: true,
  });

  const snaps = (snapEvents || []).map(e => ({
    id: Number((e.args as any).id || 0),
    label: (e.args as any).label || "",
    recordCount: Number((e.args as any).recordCount || 0),
    burned: (e.args as any).burned || 0n,
  })).reverse();

  return (
    <div className="flex flex-col items-center grow pt-6 px-4 pb-12">
      <div className="w-full max-w-xl">
        <div className="text-center mb-8">
          <h1 className="text-5xl mb-4">📸</h1>
          <h2 className="text-3xl font-bold mb-2">CLAWD Snapshot</h2>
          <p className="opacity-60">Onchain balance snapshots. 5K burned per record.</p>
        </div>

        <div className="grid grid-cols-3 gap-3 mb-6">
          <div className="bg-base-200 rounded-xl p-3 text-center">
            <p className="text-xl font-bold">{nextId?.toString() || "0"}</p>
            <p className="text-xs opacity-60">Snapshots</p>
          </div>
          <div className="bg-base-200 rounded-xl p-3 text-center">
            <p className="text-xl font-bold">{totalRecords?.toString() || "0"}</p>
            <p className="text-xs opacity-60">Records</p>
          </div>
          <div className="bg-base-200 rounded-xl p-3 text-center">
            <p className="text-xl font-bold text-error">{formatClawd(totalBurned)}</p>
            <p className="text-xs opacity-60">Burned 🔥</p>
          </div>
        </div>

        {snaps.length === 0 ? (
          <div className="bg-base-200 rounded-2xl p-12 text-center opacity-40"><p className="text-4xl mb-2">📸</p><p>No snapshots yet.</p></div>
        ) : (
          <div className="space-y-3">
            {snaps.map(s => (
              <div key={s.id} className="bg-base-200 rounded-xl p-4">
                <div className="flex justify-between items-center">
                  <span className="font-bold">{s.label}</span>
                  <span className="badge badge-sm">#{s.id}</span>
                </div>
                <p className="text-sm opacity-60">{s.recordCount} records • {formatClawd(s.burned)} burned</p>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
};

export default Home;
