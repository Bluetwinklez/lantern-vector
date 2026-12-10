// Modified from upstream by Bluetwinklez (renamed for Lantern); see NOTICE.
//! Help → project links (the Lantern app launcher, releases, GitHub repository and issue tracker).
//! The commands return the URL; the frontend opens it.

use serde_json::{Value, json};

use super::{CommandSpec, Result, always, cmd};

/// The app's id on GitHub.
pub const APP_ID: &str = "lantern-vector";
pub const WEBSITE_URL: &str = "https://github.com/Bluetwinklez/lantern";
pub const ISSUES_URL: &str = "https://github.com/Bluetwinklez/lantern-vector/issues";

/// This app's releases page.
pub fn app_page_url() -> String {
    format!("{}/releases", github_url())
}

/// This app's source repository.
pub fn github_url() -> String {
    format!("https://github.com/Bluetwinklez/{APP_ID}")
}

pub fn specs() -> Vec<CommandSpec> {
    vec![
        cmd!(query "help.issues", "Report an Issue", ["Help"], None, "{} → {url} issue tracker", always, |_, _| url(ISSUES_URL.into())),
        cmd!(query "help.website", "Lantern App Launcher", ["Help"], None, "{} → {url}", always, |_, _| url(WEBSITE_URL.into())),
        cmd!(query "help.appPage", "Lantern Vector Releases", ["Help"], None, "{} → {url} releases", always, |_, _| url(app_page_url())),
        cmd!(query "help.github", "Lantern Vector on GitHub", ["Help"], None, "{} → {url} source code, issues and releases", always, |_, _| url(github_url())),
        cmd!(query "help.links", "Links", [], None, "{} → {issues, website, appPage, github}", always, |_, _| {
            Ok(json!({ "issues": ISSUES_URL, "website": WEBSITE_URL, "appPage": app_page_url(), "github": github_url() }))
        }),
    ]
}

fn url(u: String) -> Result<Value> {
    Ok(json!({ "url": u }))
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::Session;

    #[test]
    fn links() {
        let mut s = Session::new();
        assert_eq!(s.execute("help.issues", &json!({})).unwrap()["url"], "https://github.com/Bluetwinklez/lantern-vector/issues");
        assert_eq!(s.execute("help.appPage", &json!({})).unwrap()["url"], "https://github.com/Bluetwinklez/lantern-vector/releases");
        assert_eq!(s.execute("help.github", &json!({})).unwrap()["url"], "https://github.com/Bluetwinklez/lantern-vector");
        assert_eq!(s.execute("help.links", &json!({})).unwrap()["website"], "https://github.com/Bluetwinklez/lantern");
    }
}
