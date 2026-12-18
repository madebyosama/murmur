import { describe, expect, it } from "vitest";
import { projectRef } from "./project-ref";

describe("projectRef", () => {
  it("reads the ref from a hosted Supabase URL", () => {
    expect(projectRef("https://abcdefghijklmnop.supabase.co")).toBe("abcdefghijklmnop");
  });
  it("calls the local stack local", () => {
    expect(projectRef("http://127.0.0.1:54321")).toBe("local");
  });
  it("doesn't trust a look-alike host", () => {
    expect(projectRef("https://evil.supabase.co.example.com")).toBe("local");
  });
});
