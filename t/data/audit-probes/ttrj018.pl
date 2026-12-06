sub inv { my %h = @_; return reverse %h } my %i = inv(a => 1, b => 2); print join(",", map { "$_=$i{$_}" } sort keys %i), "\n";
