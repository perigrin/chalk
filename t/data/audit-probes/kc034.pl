my %h; my $r = \$h{n}; $h{n}++ for 1 .. 3; $$r += 10; print "$h{n}\n";
