sub sees { $_ } for (qw(a)) { local $_ = "b"; print sees(), "\n" } $_ = "z"; { local $_ = "y"; print sees() } print sees(), "\n";
