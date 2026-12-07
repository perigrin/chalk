our %MC = (a => { x => 'Q' }, b => { y => 'P' }); sub mcs { return sort((map { values %$_ } values %MC), 'Z') } print join(",", mcs()), "\n";
