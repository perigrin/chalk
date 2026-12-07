use feature "state"; sub isnum { my $op = shift; state %num = map { $_ => 1 } qw(Add Sub Mul); return $num{$op} ? "y" : "n" } print isnum("Add"), isnum("Div"), isnum("Mul"), "\n";
