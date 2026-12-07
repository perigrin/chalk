my %h = map { ($_ => $_ * $_) } 1 .. 3; print join(",", map { "$_>$h{$_}" } sort keys %h), "\n";
