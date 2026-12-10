my %h; $h{x}{n}++ for 1 .. 3; $h{y}{n} += 2 for 1 .. 2; print "$h{x}{n} $h{y}{n}\n";
