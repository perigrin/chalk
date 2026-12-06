package V; use overload '""' => \&str; sub str { "named" } sub new { bless {}, shift } package main; print V->new, "\n";
