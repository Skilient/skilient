// @vitest-environment jsdom
import { deflateSync } from "node:zlib";
import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { extractVerifyTargetFromPdf, extractVerifyTargetFromText, isPdfBuffer } from "@/lib/cv/pdf-extract";

const push = vi.fn();

vi.mock("next/navigation", () => ({
  useRouter: () => ({ push }),
}));

import { VerifyPdfUpload } from "@/components/cv/verify-pdf-upload";

function makePdfFile(body: string | Uint8Array, name = "cv.pdf"): File {
  const bytes = typeof body === "string" ? new TextEncoder().encode(body) : body;
  const file = new File([new Uint8Array(bytes)], name, { type: "application/pdf" });
  Object.defineProperty(file, "arrayBuffer", {
    value: () => Promise.resolve(bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.byteLength)),
  });
  return file;
}

describe("/verify PDF check discoverability (UX-106)", () => {
  afterEach(() => {
    cleanup();
  });

  beforeEach(() => {
    push.mockReset();
  });

  it("extracts CV verification code and transcript UUID from raw and FlateDecode PDF streams", async () => {
    expect(extractVerifyTargetFromText("Evidence for every item: https://skilient.com/verify/ABCDE23456")).toEqual({
      kind: "code",
      code: "ABCDE23456",
    });
    expect(extractVerifyTargetFromText("Verified CV issued by Skilient on 2 Oct 2026. Code ABCDE-23456.")).toEqual({
      kind: "code",
      code: "ABCDE23456",
    });
    expect(
      extractVerifyTargetFromText("https://skilient.com/verify/transcript/12345678-1234-4123-8123-123456789abc"),
    ).toEqual({
      kind: "transcript",
      id: "12345678-1234-4123-8123-123456789abc",
    });

    const compressed = deflateSync(Buffer.from("BT (Code ABCDE-23456.) Tj ET", "latin1"));
    const header = Buffer.from("%PDF-1.4\n1 0 obj\n<< /Filter /FlateDecode >>\nstream\n", "latin1");
    const trailer = Buffer.from("\nendstream\nendobj\n%%EOF", "latin1");
    const pdf = Buffer.concat([header, compressed, trailer]);
    expect(isPdfBuffer(pdf)).toBe(true);
    const extracted = await extractVerifyTargetFromPdf(pdf.buffer.slice(pdf.byteOffset, pdf.byteOffset + pdf.byteLength));
    expect(extracted).toEqual({ kind: "code", code: "ABCDE23456" });
  });

  it("hashes a chosen Skilient CV PDF on-device and routes directly to /verify/<code>?pdf=<sha256>", async () => {
    render(<VerifyPdfUpload />);
    const input = screen.getByTestId("verify-pdf-file");
    const file = makePdfFile("%PDF-1.4\n/URI (https://skilient.com/verify/ABCDE23456)\n%%EOF");

    fireEvent.change(input, { target: { files: [file] } });

    await waitFor(() => {
      expect(push).toHaveBeenCalledTimes(1);
    });
    expect(push.mock.calls[0]?.[0]).toMatch(/^\/verify\/ABCDE23456\?pdf=[0-9a-f]{64}$/);
  });

  it("rejects non-PDF files cleanly without routing", async () => {
    render(<VerifyPdfUpload />);
    const input = screen.getByTestId("verify-pdf-file");
    const file = makePdfFile("not a pdf at all", "notes.txt");

    fireEvent.change(input, { target: { files: [file] } });

    await waitFor(() => {
      expect(screen.getByText(/doesn't look like a PDF/i)).toBeInTheDocument();
    });
    expect(push).not.toHaveBeenCalled();
  });

  it("falls back to manual footer code entry while preserving the PDF hash when no code is embedded", async () => {
    render(<VerifyPdfUpload />);
    const input = screen.getByTestId("verify-pdf-file");
    const file = makePdfFile("%PDF-1.4\n1 0 obj\n<<>>\nendobj\n%%EOF", "scanned-cv.pdf");

    fireEvent.change(input, { target: { files: [file] } });

    await waitFor(() => {
      expect(screen.getByTestId("verify-pdf-manual-code")).toBeInTheDocument();
    });
    expect(push).not.toHaveBeenCalled();

    fireEvent.change(screen.getByLabelText(/Code from the PDF footer/i), { target: { value: "abcde-23456" } });
    fireEvent.click(screen.getByRole("button", { name: "Check this PDF" }));

    await waitFor(() => {
      expect(push).toHaveBeenCalledTimes(1);
    });
    expect(push.mock.calls[0]?.[0]).toMatch(/^\/verify\/ABCDE23456\?pdf=[0-9a-f]{64}$/);
  });
});
