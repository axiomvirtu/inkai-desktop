import React, { Component, ErrorInfo, ReactNode } from "react";

interface Props {
  children?: ReactNode;
  fallback?: ReactNode;
}

interface State {
  hasError: boolean;
  error: Error | null;
  errorInfo: ErrorInfo | null;
}

export class ErrorBoundary extends Component<Props, State> {
  public state: State = {
    hasError: false,
    error: null,
    errorInfo: null,
  };

  public static getDerivedStateFromError(error: Error): State {
    // Update state so the next render will show the fallback UI.
    return { hasError: true, error, errorInfo: null };
  }

  public componentDidCatch(error: Error, errorInfo: ErrorInfo) {
    console.error("ErrorBoundary caught an unhandled error:", error, errorInfo);
    this.setState({
      error,
      errorInfo,
    });
  }

  private handleReload = () => {
    window.location.reload();
  };

  public render() {
    if (this.state.hasError) {
      if (this.props.fallback) {
        return this.props.fallback;
      }

      return (
        <div
          style={{
            display: "flex",
            flexDirection: "column",
            alignItems: "center",
            justifyContent: "center",
            minHeight: "100vh",
            backgroundColor: "#F9FAFB",
            fontFamily: "'Inter', 'Outfit', sans-serif",
            padding: "24px",
            textAlign: "center",
            color: "#2D3436",
          }}
        >
          <div
            style={{
              backgroundColor: "#fff",
              borderRadius: "16px",
              padding: "40px 32px",
              maxWidth: "500px",
              width: "100%",
              boxShadow: "0 10px 30px rgba(0, 0, 0, 0.05)",
              border: "1px solid #E5E7EB",
            }}
          >
            {/* Visual Icon */}
            <div
              style={{
                width: "64px",
                height: "64px",
                borderRadius: "50%",
                backgroundColor: "#FEF2F2",
                color: "#E53E3E",
                display: "flex",
                alignItems: "center",
                justifyContent: "center",
                fontSize: "32px",
                margin: "0 auto 24px auto",
                boxShadow: "0 4px 10px rgba(229, 62, 62, 0.1)",
              }}
            >
              ⚠️
            </div>

            <h2
              style={{
                fontSize: "22px",
                fontWeight: "800",
                margin: "0 0 8px 0",
                color: "#111827",
              }}
            >
              Terjadi Kesalahan Sistem
            </h2>
            <p
              style={{
                fontSize: "14px",
                color: "#6B7280",
                lineHeight: "1.6",
                margin: "0 0 24px 0",
              }}
            >
              Aplikasi mendeteksi adanya error yang tidak terduga pada antarmuka. Silakan muat ulang halaman atau hubungi Administrator jika masalah terus berlanjut.
            </p>

            <button
              onClick={this.handleReload}
              style={{
                padding: "12px 24px",
                fontSize: "14px",
                fontWeight: "600",
                backgroundColor: "#E53E3E",
                color: "#fff",
                border: "none",
                borderRadius: "8px",
                cursor: "pointer",
                transition: "all 0.2s",
                boxShadow: "0 4px 14px rgba(229, 62, 62, 0.3)",
                width: "100%",
                marginBottom: "16px",
              }}
              onMouseOver={(e) => (e.currentTarget.style.backgroundColor = "#C53030")}
              onMouseOut={(e) => (e.currentTarget.style.backgroundColor = "#E53E3E")}
            >
              🔄 Muat Ulang Aplikasi
            </button>

            {this.state.error && (
              <details
                style={{
                  textAlign: "left",
                  marginTop: "20px",
                  borderTop: "1px solid #E5E7EB",
                  paddingTop: "16px",
                }}
              >
                <summary
                  style={{
                    fontSize: "12px",
                    color: "#9CA3AF",
                    cursor: "pointer",
                    outline: "none",
                    fontWeight: "600",
                    userSelect: "none",
                  }}
                >
                  Detail Diagnosis Masalah
                </summary>
                <div
                  style={{
                    backgroundColor: "#F3F4F6",
                    borderRadius: "8px",
                    padding: "12px",
                    marginTop: "8px",
                    fontSize: "11px",
                    fontFamily: "monospace",
                    color: "#374151",
                    overflowX: "auto",
                    maxHeight: "150px",
                    lineHeight: "1.4",
                    border: "1px solid #E5E7EB",
                  }}
                >
                  <strong>Error:</strong> {this.state.error.toString()}
                  {this.state.errorInfo && (
                    <div style={{ marginTop: "8px", whiteSpace: "pre-wrap" }}>
                      <strong>Stack Trace:</strong>
                      {this.state.errorInfo.componentStack}
                    </div>
                  )}
                </div>
              </details>
            )}
          </div>
        </div>
      );
    }

    return this.props.children;
  }
}

export default ErrorBoundary;
