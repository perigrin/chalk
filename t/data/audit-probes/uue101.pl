my %h = (1=>"a", "01"=>"b", 1.0=>"c", "1.0"=>"d", 1e0 => "e"); print join(",", map {"$_=$h{$_}"} sort keys %h), "\n"; my %g = (a=>1, a=>2); print "$g{a}", scalar(keys %g), "\n";
