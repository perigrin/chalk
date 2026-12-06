$_ = "top"; { local $_ = "in"; print } print "$_\n";
