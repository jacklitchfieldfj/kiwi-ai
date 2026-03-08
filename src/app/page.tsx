import { createClient } from "@/lib/supabase/server";

export default async function Home() {
  const supabase = await createClient();
  const { data: exercises, error } = await supabase
    .from("exercises")
    .select("name, category")
    .order("category")
    .limit(10);

  return (
    <div className="min-h-screen bg-black text-white p-8">
      <h1 className="text-3xl font-bold mb-4">Kiwi AI</h1>
      <p className="text-zinc-400 mb-8">Database connection test</p>

      {error ? (
        <p className="text-red-500">Error: {error.message}</p>
      ) : (
        <div>
          <p className="text-green-500 mb-4">
            Connected! Found {exercises?.length} exercises:
          </p>
          <ul className="space-y-2">
            {exercises?.map((ex) => (
              <li key={ex.name} className="text-zinc-300">
                <span className="text-zinc-500">{ex.category}</span> — {ex.name}
              </li>
            ))}
          </ul>
        </div>
      )}
    </div>
  );
}
