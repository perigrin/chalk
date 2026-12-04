$_ = "a b  c"; my @w = split; my @x = split ' '; my ($f, @r) = split /\s+/; print scalar(@w), scalar(@x), "$f@r\n";
