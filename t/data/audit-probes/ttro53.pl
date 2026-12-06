package Up; sub TIESCALAR { my $v; bless \$v, shift } sub FETCH { ${$_[0]} } sub STORE { ${$_[0]} = uc $_[1] } package main; tie my $s, "Up"; $s = "abc"; untie $s; print defined $s ? $s : "u", "\n";
