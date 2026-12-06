sub hello { "hi" } my $n = "hello"; print main->$n, __PACKAGE__->can($n)->(), "\n";
