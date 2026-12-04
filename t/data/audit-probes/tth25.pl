my @l = ("a b", "c d e"); my @w = map { split } @l; my @v = map { [split / /] } @l; print scalar(@w), scalar(@v), scalar(@{$v[1]}), "\n";
