my @a = (1,2,3); my $str = "@a[0..1]"; my $n = "$#a"; my $e = "${\ scalar @a}"; my $t = "@{[ map { $_ * 2 } @a ]}"; my $u = "$a[1]$a[-1]$a[$#a]"; print "$str$n$e$t$u\n";
