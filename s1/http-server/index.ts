import { serve } from "bun";

export const httpServe = async () => {
  const server = serve({
    port: 8080,

    routes: {
      "/api/status": Response.json({ message: "OK" }, { status: 200 }),
      "/api/users/:id": (req) => {
        return Response.json(
          { message: `Hello ${req.params.id}` },
          { status: 200 },
        );
      },
      "/api/guarded": (req) => {
        if (req.headers.get("x-api-key") !== "1234") {
          return Response.json({ message: "Unauthorized" }, { status: 401 });
        }
        return Response.json({ message: "Hello admin" }, { status: 200 });
      },
    },
  });

  console.log(`Server running on port http://localhost:8080`);
  return server;
};

if (import.meta.main) {
  console.log("Starting server...");
  httpServe();
}
