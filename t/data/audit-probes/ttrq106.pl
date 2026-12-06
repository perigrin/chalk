my ($get, $set) = do { my $v = 0; (sub { $v }, sub { $v = shift }) }; $set->(5); print $get->(), "\n";
