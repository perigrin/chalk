sub ctx { wantarray ? 'L' : 'S' } sub outer { return ctx() } my @a = outer(); my $s = outer(); print "$a[0]$s\n";
