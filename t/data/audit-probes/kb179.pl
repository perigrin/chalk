my %h = (x => 1, y => 2); ($h{x}, $h{y}) = ($h{y}, $h{x}); print "$h{x}$h{y}\n";
