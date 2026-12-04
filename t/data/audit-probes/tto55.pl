sub c1 { my $x = shift; $x and return "t"; wantarray ? () : undef } my @a = c1(0); my $s = c1(0); print scalar(@a), defined $s ? "d" : "u", "\n";
