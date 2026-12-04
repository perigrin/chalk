my %h; $h{a}{b}{c} = 1; $h{x}[2] = 3; push @{$h{l}}, 1, 2; $h{n}++; $h{s} .= "z"; my $t = exists $h{q}{r} ? "y" : "n"; print join(",", sort keys %h), "|", scalar(@{$h{x}}), "|$h{n}$h{s}$t\n";
