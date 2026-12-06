sub f1 { 1 } my $c = \&f1; print defined(&$c) ? "d" : "u", "\n";
