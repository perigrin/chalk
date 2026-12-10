my %h; $h{x}{y} //= 'd'; $h{x}{y} .= 'e'; my $r = $h{x}; $r->{y} =~ s/d/D/; print "$h{x}{y}\n";
