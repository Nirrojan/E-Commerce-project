import React, { useState } from "react";
import { Link, useLocation, useNavigate, useSearchParams } from "react-router-dom";
import { useAuth } from "../context/AuthContext";

export default function Register() {
  const location = useLocation();
  const navigate = useNavigate();
  const [searchParams] = useSearchParams();

  const [form, setForm] = useState({
    name: "",
    email: searchParams.get("email") || "",
    password: "",
    confirm: ""
  });

  const [error, setError] = useState(
    location.state?.registrationError || ""
  );
  const [loading, setLoading] = useState(false);

  const { startRegistration } = useAuth();

  function change(event) {
    const { name, value } = event.target;
    setForm((current) => ({ ...current, [name]: value }));
  }

  async function submitDetails(event) {
    event.preventDefault();
    setError("");

    const name = form.name.trim();
    const email = form.email.trim().toLowerCase();

    if (!name) {
      setError("Please enter your name.");
      return;
    }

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
        name,
        email,
        password: form.password
      });

      navigate(`/verify-otp?email=${encodeURIComponent(email)}`, {
        replace: true,
        state: {
          notice: result.message ||
            "A verification code has been sent to your email address."
        }
      });
    } catch (err) {
      setError(err.message || "Could not start registration. Please try again.");
    } finally {
      setLoading(false);
    }
  }

  return (
    <div className="container py-5">
      <div className="form-panel mx-auto">
        <span className="eyebrow">JOIN OUR COMMUNITY</span>

        <h1 className="section-title mt-2">Create your account</h1>
        <p className="text-muted mb-4">
          Your next favourite beauty ritual starts here.
        </p>

        {error && (
          <div className="alert alert-danger" role="alert">
            {error}
          </div>
        )}

        <form onSubmit={submitDetails}>
          <label className="form-label" htmlFor="register-name">Full name</label>
          <input
            id="register-name"
            className="form-control mb-3"
            name="name"
            autoComplete="name"
            maxLength="120"
            required
            value={form.name}
            onChange={change}
          />

          <label className="form-label" htmlFor="register-email">Email address</label>
          <input
            id="register-email"
            className="form-control mb-3"
            name="email"
            type="email"
            autoComplete="email"
            required
            value={form.email}
            onChange={change}
          />

          <label className="form-label" htmlFor="register-password">Password</label>
          <input
            id="register-password"
            className="form-control mb-3"
            name="password"
            type="password"
            autoComplete="new-password"
            minLength="8"
            required
            value={form.password}
            onChange={change}
          />

          <label className="form-label" htmlFor="register-confirm">Confirm password</label>
          <input
            id="register-confirm"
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

        <p className="small text-center mt-4 mb-0">
          Already registered?{" "}
          <Link className="text-link" to="/login">Sign in</Link>
        </p>
      </div>
    </div>
  );
}
