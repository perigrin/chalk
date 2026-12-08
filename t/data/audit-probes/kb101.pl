sub sw { @_[0, 1] = @_[1, 0] } my ($p, $q) = (1, 2); sw($p, $q); print "$p $q\n";
