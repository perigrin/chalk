my @r = ([[1, 2], [3]], [[4]]); print join("|", map { join(' ', map { scalar(@$_) } $_->@*) } @r), "\n";
