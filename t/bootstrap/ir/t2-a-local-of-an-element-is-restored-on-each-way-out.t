# ABOUTME: a `local` of a hash element -- with no value, under a condition, or a `delete local` -- is put back
# ABOUTME: once on each way out of its block: its end, a next, a last, a return.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();


sub same ( $src, $name ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src;
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // '', "\n", $r->{llvm}{out} // '', "want\n", $r->{perl}{out} // '';
}

same( <<'EOP', q{a local with no value} );
my $b = { fn => { s => 1, k => 2 } }; sub show { join ',', map { "$_=" . ($b->{fn}{$_} // 'u') } sort keys $b->{fn}->%* } sub f { { local $b->{fn}{s}; print show(), "\n"; $b->{fn}{k}++ } print show(), "\n"; return 3 } f(); { local $b->{fn}{zz}; print show(), "\n" } print show(), "\n";
EOP

same( <<'EOP', q{delete local, a return in between} );
my $b = { fn => { s => 1, k => 2 } }; sub show { join ',', map { "$_=" . ($b->{fn}{$_} // 'u') } sort keys $b->{fn}->%* } sub f { my ($x) = @_; my $w = delete local $b->{fn}{s}; my $q = $w // 'none'; print show(), " $q\n"; return $q if $x; $b->{fn}{s} = 9; return show() } print f(1), "\n", show(), "\n", f(0), "\n", show(), "\n"; delete $b->{fn}{s}; print f(0), "\n", show(), "\n";
EOP

same( <<'EOP', q{under an unless} );
my $b = { fn => { s => 1, k => 2 } }; sub show { join ',', map { "$_=" . ($b->{fn}{$_} // 'u') } sort keys $b->{fn}->%* } sub f { my ($x) = @_; local $b->{fn}{s} = 0 unless $x; local $b->{fn}{n} = 5 if $x > 1; $b->{fn}{s} .= '!'; return show() } print f($_), " | ", show(), "\n" for 0, 1, 2;
EOP

same( <<'EOP', q{under a condition, with an early return} );
my $b = { fn => { s => 1, k => 2 } }; sub show { join ',', map { "$_=" . ($b->{fn}{$_} // 'u') } sort keys $b->{fn}->%* } sub f { my ($x) = @_; return do { local $b->{fn}{s} = 0 unless $x; local $b->{fn}{k} = 7 unless $x; show() } if $x < 2; return 'big' } print f($_), " | ", show(), "\n" for 0, 1, 2;
EOP

same( <<'EOP', q{a next before it, in a loop} );
my $b = { fn => { s => 1, k => 2 } }; sub show { join ',', map { "$_=" . ($b->{fn}{$_} // 'u') } sort keys $b->{fn}->%* } sub f { for my $x (@_) { next if $x == 2; next unless $x; local $b->{fn}{s} = "x$x"; print show(), "\n" } print show(), "\n" } f(1, 2, 0, 3);
EOP

same( <<'EOP', q{a last after it, in a loop} );
my $b = { fn => { s => 1, k => 2 } }; sub show { join ',', map { "$_=" . ($b->{fn}{$_} // 'u') } sort keys $b->{fn}->%* } sub f { for my $x (@_) { next if $x == 2; local $b->{fn}{s} = "x$x"; print show(), "\n"; last if $x == 3; } print show(), "\n" } f(1, 2, 0, 3, 4);
EOP

same( <<'EOP', q{conditions in a loop} );
my $b = { fn => { s => 1, k => 2 } }; sub show { join ',', map { "$_=" . ($b->{fn}{$_} // 'u') } sort keys $b->{fn}->%* } sub f { my ($x) = @_; for my $i (0, 1) { local $b->{fn}{s} = "i$i" if $x == $i; print show(), "\n"; next if $i; print "-\n" } if ($x) { local $b->{fn}{k} = 5 if $x > 1; print show(), "\n" } } f($_) for 0, 1, 2; print show(), "\n";
EOP

same( <<'EOP', q{a loop left by last after the local} );
my $b = { fn => { s => 1 } }; sub show { $b->{fn}{s} } sub f { for my $x (@_) { local $b->{fn}{s} = "x$x"; print show(), "\n"; last if $x == 3 } print show(), "\n" } f(1, 0, 3, 4);
EOP

same( <<'EOP', q{and statements after the last} );
my $b = { fn => { s => 1 } }; sub show { $b->{fn}{s} } sub f { for my $x (@_) { local $b->{fn}{s} = "x$x"; print show(), "\n"; last if $x == 3; print "m\n" } print show(), "\n" } f(1, 0, 3, 4);
EOP

same( <<'EOP', q{a next before the local, a last after it} );
my $b = { fn => { s => 1 } }; sub show { $b->{fn}{s} } sub f { for my $x (@_) { next if $x == 2; local $b->{fn}{s} = "x$x"; print show(), "\n"; last if $x == 3; print "m\n" } print show(), "\n" } f(1, 2, 0, 3, 4);
EOP

same( <<'EOP', q{a next before the local} );
my $b = { fn => { s => 1 } }; sub show { $b->{fn}{s} } sub f { for my $x (@_) { next if $x == 2; local $b->{fn}{s} = "x$x"; print show(), "\n"; } print show(), "\n" } f(1, 2, 0, 3, 4);
EOP

same( <<'EOP', q{a while, a next either side} );
my $b = { fn => { s => 1 } }; sub show { $b->{fn}{s} } sub f { my $i = 0; while ($i < 3) { $i++; next if $i == 2; local $b->{fn}{s} = "x$i"; print show(), "\n"; next if $i == 3 } print show(), "\n" } f();
EOP

done_testing;
