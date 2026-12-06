eval { my $x = 1 / 0 }; print $@ =~ /division by zero/ ? "div\n" : "no\n";
