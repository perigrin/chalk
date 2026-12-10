my $b = { n => 0 }; sub f { local $b->{n} = $b->{n} + 1; my @o = ($b->{n}); push @o, f() if $b->{n} < 3; @o } print join(',', f()), " $b->{n}\n";
