// -------------------------------------------------------------------------------------------------
// int const* is equivalent to const int*.

const int i = 23;   // works
int const j = 121;  // works, too



// -------------------------------------------------------------------------------------------------
// Pass-by-value + move idiom:
// - Accepts both lvalues and rvalues.
// - Lvalues are copied into the parameter; rvalues are moved.
// - std::move transfers the parameter's contents into the member.
// - Avoids writing separate overloads for lvalues and rvalues.
// - Simple, modern, and efficient for types that support cheap moves.
void set_dest_only_region(std::unordered_set<baldr::GraphId> region) {
    my_param_ = std::move(region);
}

