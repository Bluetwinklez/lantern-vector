// Modified from upstream by Bluetwinklez (renamed for Lantern); see NOTICE.
use lantern::menu::Node;
use serde_json::json;
use lantern_vector_tools::addons::enclosing_lasso;

use crate::menus::cp;

pub fn menu() -> Vec<Node> {
    vec![cp("Enclosing Lasso Tool", "tool.select", json!({"tool": enclosing_lasso::ID}))]
}
