my $s = { n => 1 }; my $r = \$s->{n}; my $c = $s; $c->{n} = 5; $$r++; print "$s->{n}\n";
