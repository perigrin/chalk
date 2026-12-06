package Up; sub TIESCALAR { my $v = "init"; bless \$v, shift } sub FETCH { ${$_[0]} } sub STORE { ${$_[0]} = $_[1] } package main; my $o = tie my $s, "Up"; print ref($o), ref(tied $s), $s, "\n";
