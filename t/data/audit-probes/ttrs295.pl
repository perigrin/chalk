sub c1 { e0() || undef } sub e0 { () } my @a = c1(); print scalar(@a), "\n";
