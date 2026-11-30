import React, { useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import { useAuth } from "../context/AuthContext";

export default function Register() {
  const [form, setForm] = useState({
    name: "",
    email: "",
    password: "",
    confirm: ""
  });

  const [otp, setOtp] = useState("");
  const [stage, setStage] = useState("details");
  const [error, setError] = useState("");
  const [message, setMessage] = useState("");
  const [loading, setLoading] = useState(false);
  const [resending, setResending] = useState(false);

  const {
    startRegistration,
    verifyRegistrationOtp,
    resendRegistrationOtp
  } = useAuth();

  const navigate = useNavigate();


  function change(e) {
    setForm({
      ...form,
      [e.target.name]: e.target.value
    });
  }


  async function submitDetails(e) {
    e.preventDefault();
    setError("");
    setMessage("");

    if (form.password.length < 8) {
      setError("Use at least 8 characters for your password.");
      return;
    }

    if (form.password !== form.confirm) {
      setError("Passwords do not match.");
      return;
    }

    setLoading(true);

    try {
      const result = await startRegistration({
        name: form.name.trim(),
        email: form.email.trim(),
        password: form.password
      });

      setStage("otp");
      setMessage(
        result.message || "A verification code has been sent to your email."
      );
    } catch (err) {
      setError(err.message || "Could not start registration. Please try again.");
    } finally {
      setLoading(false);
    }
  }


  async function submitOtp(e) {
    e.preventDefault();
    setError("");
    setMessage("");

    if (!/^\d{6}$/.test(otp)) {
      setError("Enter the six-digit code from your email.");
      return;
    }

    setLoading(true);

    try {
      await verifyRegistrationOtp(form.email.trim(), otp);
      navigate("/home", { replace: true });
    } catch (err) {
      setError(err.message || "Code verification failed. Please try again.");
    } finally {
      setLoading(false);
    }
  }


  async function resendOtp() {
    setError("");
    setMessage("");
    setResending(true);

    try {
      const result = await resendRegistrationOtp(form.email.trim());
      setMessage(result.message || "A new verification code has been sent.");
      setOtp("");
    } catch (err) {
      setError(err.message || "Could not resend the code.");
    } finally {
      setResending(false);
    }
  }


  function backToDetails() {
    setStage("details");
    setOtp("");
    setError("");
    setMessage("");
  }


  return (
    <div className="container py-5">
      <div className="form-panel mx-auto">
        <span className="eyebrow">JOIN OUR COMMUNITY</span>

        <h1 className="section-title mt-2">
          {stage === "details" ? "Create your account" : "Verify your email"}
        </h1>

        <p className="text-muted mb-4">
          {stage === "details"
            ? "Your next favourite beauty ritual starts here."
            : `Enter the six-digit code sent to ${form.email}.`}
        </p>

        {error && (
          <div className="alert alert-danger" role="alert">
            {error}
          </div>
        )}

        {message && (
          <div className="alert alert-info" role="status">
            {message}
          </div>
        )}

        {stage === "details" ? (
          <form onSubmit={submitDetails}>
            <label className="form-label">Full name</label>
            <input
              className="form-control mb-3"
              name="name"
              autoComplete="name"
              maxLength="120"
              required
              value={form.name}
              onChange={change}
            />

            <label className="form-label">Email address</label>
            <input
              className="form-control mb-3"
              name="email"
              type="email"
              autoComplete="email"
              required
              value={form.email}
              onChange={change}
            />

            <label className="form-label">Password</label>
            <input
              className="form-control mb-3"
              name="password"
              type="password"
              autoComplete="new-password"
              minLength="8"
              required
              value={form.password}
              onChange={change}
            />

            <label className="form-label">Confirm password</label>
            <input
              className="form-control mb-4"
              name="confirm"
              type="password"
              autoComplete="new-password"
              required
              value={form.confirm}
              onChange={change}
            />

            <button
              className="btn btn-dark btn-lg w-100"
              type="submit"
              disabled={loading}
            >
              {loading ? "Sending verification code..." : "Continue"}
            </button>
          </form>
        ) : (
          <form onSubmit={submitOtp}>
            <label className="form-label">Verification code</label>
            <input
              className="form-control form-control-lg text-center mb-3"
              type="text"
              inputMode="numeric"
              autoComplete="one-time-code"
              maxLength="6"
              pattern="[0-9]{6}"
              placeholder="000000"
              required
              value={otp}
              onChange={(e) => setOtp(e.target.value.replace(/\D/g, "").slice(0, 6))}
            />

            <button
              className="btn btn-dark btn-lg w-100"
              type="submit"
              disabled={loading || otp.length !== 6}
            >
              {loading ? "Verifying..." : "Verify and create account"}
            </button>

            <button
              className="btn btn-outline-dark w-100 mt-3"
              type="button"
              onClick={resendOtp}
              disabled={resending || loading}
            >
              {resending ? "Sending..." : "Resend verification code"}
            </button>

            <button
              className="btn btn-link w-100 mt-2"
              type="button"
              onClick={backToDetails}
              disabled={loading || resending}
            >
              Back to registration details
            </button>
          </form>
        )}

        <p className="small text-center mt-4 mb-0">
          Already registered?{" "}
          <Link className="text-link" to="/login">
            Sign in
          </Link>
        </p>
      </div>
    </div>
  );
}
