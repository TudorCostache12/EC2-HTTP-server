import React  from "react";
import "./LandingPage.css";

function LandingPage() {
  return (
    <div className="hero">
      <h1 className="title">Welcome!</h1>

      <p className="subtitle">
        You are now on Tudor's test server
      </p>

      <div className="stack">
        <span>Provisioned with Terraform</span>
        <span>Configured with Ansible</span>
        <span>Hosted on Nginx</span>
        <span>Made with passion</span>
      </div>

      <a
        href="https://github.com/TudorCostache12/EC2-HTTP-server"
        target="_blank"
        rel="noopener noreferrer"
        className="repo-link"
      >
        View GitHub Repository →
      </a>
    </div>
  );
}

export default LandingPage;