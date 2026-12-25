# ABOUTME: A class's array or hash field is a list where a list is asked, and may be referenced, in a method only called
# ABOUTME: on what nobody knows the class of (`sub f ($o) { $o->kids->@* }`) as in any other.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42; use experimental 'class'; no warnings; $src\n"; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

for my $src (
    q{class R { field @k = (3,4); method kr { \@k } method n { my $r = $self->kr; push @$r, 5; "@k" } } print R->new->n, "\n";
},
    q{class R { field @k = (3,4); field %h = (a => 1); method kr { return \@k } method hr { \%h } } my $o = R->new; push $o->kr->@*, 1; $o->hr->{b} = 2; print join(",", $o->kr->@*, sort keys $o->hr->%*), "\n";
},
    q{class R { field @k; method add ($x) { push @k, $x } method kids { [@k] } } my $o = R->new; $o->add(5); $o->add(6); print $o->kids->@*, "\n";
},
    q{class R { field %k = (5, 6); method kids { [%k] } method h { +{%k} } method b { my %z = (%k, 1, 2); join ",", map { "$_$z{$_}" } sort keys %z } } my $o = R->new; print $o->kids->@*, $o->h->{5}, $o->b, "\n";
},
    q{class R { field @k; method add ($x) { push @k, $x; $self } method kids { [@k] } } sub f ($o) { my @s = (1); my @kids = $o->kids()->@*; push @s, @kids; return "@s" } print f(R->new->add(5)->add(6)), "\n";
},
    q{class R { field @k = (5,6); method kids { return [@k] } } sub f ($o) { my @s = (1); push @s, $o->kids()->@*; return "@s" } print f(R->new), "\n";
},
    q{class R { field @k = (5,6); method kids { return [@k] } } sub f ($o) { my @s = $o->kids()->@*; return "@s" } print f(R->new), "\n";
},
    q{class R { method w { $_ = 9 } } sub f ($o) { my @a = (1, 2); $o->w for @a; return "@a" } print f(R->new), "\n";
},
    q{class R { method p { print "[$_]" } } sub f ($o) { my @a = (1, 2); $o->p for @a } f(R->new); print "\n";
},
    q{class R { field @k; method add ($x) { push @k, $x; return } method ks { return @k } } my $o = R->new; $o->add(5); $o->add(6); my @a = $o->ks; print "@a", scalar($o->ks), "\n";
},
    q{class R { field @k = (1, 2); method ks { return @k } } my $o = R->new; my @a = $o->ks; print "@a", scalar($o->ks), "\n";
},
    q{class R { field @k = (1, 2); field %h; method ks { return @k } method add ($x) { push @k, $x; $h{$x} = 1; return } method n { my @a = $self->ks; my $n = $self->ks; my ($f) = $self->ks; push @a, 9; return "@a|$n|$f|@k" } } sub f ($o) { my @l = map { $_ + 1 } $o->ks; for my $x ($o->ks) { push @l, $x } return "@l|" . scalar($o->ks) } my $o = R->new; $o->add(5); print $o->n, " ", f($o), "\n";
},
) { my $r = tap($src); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

done_testing;
