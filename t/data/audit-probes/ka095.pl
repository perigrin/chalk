sub inner { wantarray ? "L" : "S" } sub outer { return inner() } my @a = outer(); my $s = outer(); print "$a[0]$s\n";
