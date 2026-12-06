sub keysof(\%) { join ",", sort keys %{$_[0]} } my %h = (a => 1, b => 2); print keysof(%h), "\n";
