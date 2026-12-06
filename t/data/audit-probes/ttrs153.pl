my $x = 1; sub c { $x = 9; "c" } local $SIG{__WARN__} = sub { print @_ }; warn $x, c(), "\n";
