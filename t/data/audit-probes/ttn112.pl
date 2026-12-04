sub c1 { my @r = @_; return @r if @r > 1; ((), ()) } my @a = c1(1); my @b = c1(1, 2); print scalar(@a), scalar(@b), "\n";
