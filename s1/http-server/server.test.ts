import { describe, test, expect, beforeAll, afterAll } from "bun:test";
import { httpServe } from ".";

const BASE_URL = `http://localhost:8080`;
let server: any;

beforeAll(async () => {
  console.log("Starting HTTP server...");
  server = await httpServe();
});

afterAll(() => {
  console.log("Stopping HTTP server...");
  if (server) {
    server.stop();
  }
});

describe("HTTP Server", () => {
  describe("GET /api/status", () => {
    test("should return OK status", async () => {
      const response = await fetch(`${BASE_URL}/api/status`);
      const data = await response.json();

      expect(response.status).toBe(200);
      expect(data).toEqual({ message: "OK" });
    });

    // test("should fail", () => {
    //   expect(1).toBe(2);
    // });
  });

  describe("GET /api/users/:id", () => {
    test("should return greeting with user ID", async () => {
      const response = await fetch(`${BASE_URL}/api/users/123`);
      const data = await response.json();

      expect(response.status).toBe(200);
      expect(data).toEqual({ message: "Hello 123" });
    });

    test("should work with string IDs", async () => {
      const response = await fetch(`${BASE_URL}/api/users/john`);
      const data = await response.json();

      expect(response.status).toBe(200);
      expect(data).toEqual({ message: "Hello john" });
    });

    test("should work with special characters in ID", async () => {
      const response = await fetch(`${BASE_URL}/api/users/user-456`);
      const data = await response.json();

      expect(response.status).toBe(200);
      expect(data).toEqual({ message: "Hello user-456" });
    });
  });

  describe("GET /api/guarded", () => {
    test("should return 401 when no API key is provided", async () => {
      const response = await fetch(`${BASE_URL}/api/guarded`);
      const data = await response.json();

      expect(response.status).toBe(401);
      expect(data).toEqual({ message: "Unauthorized" });
    });

    test("should return 401 when incorrect API key is provided", async () => {
      const response = await fetch(`${BASE_URL}/api/guarded`, {
        headers: {
          "x-api-key": "wrong-key",
        },
      });
      const data = await response.json();

      expect(response.status).toBe(401);
      expect(data).toEqual({ message: "Unauthorized" });
    });

    test("should return 200 when correct API key is provided", async () => {
      const response = await fetch(`${BASE_URL}/api/guarded`, {
        headers: {
          "x-api-key": "1234",
        },
      });
      const data = await response.json();

      expect(response.status).toBe(200);
      expect(data).toEqual({ message: "Hello admin" });
    });
  });
});
