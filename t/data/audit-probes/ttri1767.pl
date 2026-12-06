my %h; my $c = defined $h{a}{b}{c}; print join(",", sort keys %h), "|", join(",", sort keys %{$h{a}}), "\n";
