# ABOUTME: The self-host ratchet: one chalk t/ file as a program through B::SoN, SoN::Verify,
# ABOUTME: chalk's T2 and lli, its TAP against perl's; the baseline and the gain or loss against it.
package Chalk::CodeGen::Harness::SelfHost;
use v5.42.0;

our $BASELINE = 't/data/self-host-baseline.tsv';

# (perl's own lexical import, which B::SoN and T2 compile)
sub import ( $class, @names ) {
    my %sub = (
        test_files => \&test_files, ratchet_files => \&ratchet_files, modules_loaded => \&modules_loaded,
        run_one => \&run_one, cache_dir => \&cache_dir, work_list => \&work_list, run_order => \&run_order,
        compare => \&compare, read_baseline => \&read_baseline, write_baseline => \&write_baseline,
        '$BASELINE' => \$BASELINE,
    );
    no warnings 'experimental::builtin';
    builtin::export_lexically( $_ => $sub{$_} // die "$_ is not exported by $class" ) for @names;
    return;
}
my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
my $INC = '-Ilib -It/lib' . ( -d 't/bootstrap/lib' ? ' -It/bootstrap/lib' : '' );

# The stages, the first one a file fails at (or TAP_SAME, the one that passes):
#   SKIP        the file string-evals generated code (owner: not compiled)
#   SON         B::SoN refused or wrote no wire
#   VERIFY      SoN::Verify found a broken rule in the program's graph
#   LOAD / T2   chalk's loader or its lowering refused
#   LLC / LLI   the LLVM IR does not assemble, or the program stopped
#   TAP_DIFFERS it ran and printed something else than perl
#   TAP_SAME    it printed perl's TAP
sub test_files () { return sort grep { !m{/data/} } split /\n/, qx(find t -name '*.t' -type f) }

# The ratchet's files: t/bootstrap/ir for now (owner); all of t/ later.
sub ratchet_files () { return grep { m{^t/bootstrap/ir/} } test_files() }

sub _slurp ($f) { open my $h, '<', $f or return ''; local $/; return <$h> // '' }
sub _one_line ($s) { $s //= ''; $s =~ s/\s+at \S+ line \d+.*//s; $s =~ s/\s+/ /g; $s =~ s/^\s+|\s+$//g; $s =~ s/^(?:GAP:\s*)+//; return substr( $s, 0, 300 ) }

# _perl_run($file, $errfile) -> (stdout, modules, [their files]): the file run
# by perl, the reference TAP. modules is how many modules perl has loaded by the
# end (chalk's and everyone else's: each is code chalk has to compile), from
# %INC in an END block, so a `do` or `require` at run time counts, as
# grammar-conformance's harness does; -1 (and no files) when the run never
# reached its END.
sub _perl_run ( $file, $err ) {
    my $out = qx(timeout 900 $^X $INC -MChalk::CodeGen::Harness::SelfHost::IncCount $file 2>$err </dev/null);
    my ($l) = reverse grep {/^SELFHOST-INC\t/} split /\n/, _slurp($err);
    return ( $out, -1, undef ) unless $l;
    my ( undef, $n, @files ) = split /\t/, $l;
    return ( $out, $n, \@files );
}

sub modules_loaded ($file) {
    require Chalk::Test::Temp;
    return ( _perl_run( $file, Chalk::Test::Temp->dir . '/modules_loaded.err' ) )[1];
}

# The wire cache: a file's wire is B::SoN's answer to the producer and the
# sources the file loads, so it is kept by a hash of those and made again only
# when one changes. One producer's wires are kept, the others removed: the cache
# cannot grow past one producer's worth.
my ( $PRODUCER, $CACHE );
sub _producer_hash () {
    return $PRODUCER //= do {
        require Digest::SHA;
        my $d = Digest::SHA->new(256);
        $d->add( $_ =~ s/\A\Q$SON\E//r, _slurp($_) ) for sort split /\n/, qx(find $SON -type f);
        $d->hexdigest;
    };
}

sub cache_dir () {
    return $CACHE //= do {
        my $root = $ENV{CHALK_SELFHOST_CACHE} // ( $ENV{TMPDIR} // '/tmp' ) . "/chalk-selfhost-$<";
        my $d    = "$root/" . _producer_hash();
        require File::Path;
        File::Path::make_path($d);
        File::Path::remove_tree($_) for grep { $_ ne $d && -d } glob "$root/*";
        $d;
    };
}

sub _wire_key ( $file, $loaded ) {
    require Digest::SHA;
    my $d = Digest::SHA->new(256);
    $d->add( "$^V\0$INC\0$file\0", _slurp($file) );
    $d->add( "\0$_\0", _slurp($_) ) for @$loaded;
    return $d->hexdigest;
}

# run_one($file, $dir) -> [stage, why, modules, seconds]. Work files go in $dir.
# seconds is the whole run of the file; a wire from the cache counts the
# seconds B::SoN took to make it, so the time does not depend on the cache.
sub run_one ( $file, $dir ) {
    require Time::HiRes;
    my $t0 = Time::HiRes::time();
    ( my $k = $file ) =~ s{\W}{_}g;
    my $b = "$dir/$k";
    my ( $want, $mods, $loaded ) = _perl_run( $file, "$b.perr" );
    my $cached_son = 0;
    my ( $stage, $why ) = _stages( $file, $b, $want, $loaded, \$cached_son )->@*;
    return [ $stage, $why // '', $mods, sprintf( '%.1f', Time::HiRes::time() - $t0 + $cached_son ) ];
}

sub _stages ( $file, $b, $want, $loaded, $cached_son ) {
    return [ 'SKIP', 'string eval' ] if _slurp($file) =~ /\beval\s+(?:\$|"|qq)/;
    my $c = $loaded && cache_dir() . '/' . _wire_key( $file, $loaded );
    my $rc = 0;
    if ( $c && -e "$c.srl" ) {
        require File::Copy;
        File::Copy::copy( "$c.$_", "$b.$_" ) for qw(srl err);
        $$cached_son = _slurp("$c.secs") || 0;
    }
    else {
        my $t = Time::HiRes::time();
        system("timeout 600 $^X -I$SON $INC -MO=-q,SoN,sereal,not_package=SoN $file > $b.srl 2> $b.err");
        $rc = $? >> 8;
        $t = Time::HiRes::time() - $t;
        if ( $c && $rc != 124 ) {
            require File::Copy;
            File::Copy::copy( "$b.$_", "$c.$$.$_" ) for qw(err srl);
            if ( open my $s, '>', "$c.$$.secs" ) { print $s $t; close $s; rename "$c.$$.secs", "$c.secs" }
            rename "$c.$$.$_", "$c.$_" for qw(err srl);
        }
    }
    my $err = _slurp("$b.err");
    return [ 'SON', _one_line($1) ] if $err =~ /skipped main::__PROGRAM__: (.*)/;
    return [ 'SON', $rc == 124 ? 'B::SoN timed out (600s)' : 'no wire: ' . _one_line( ( grep {/\S/} split /\n/, $err )[0] // "exit $rc" ) ]
        unless -s "$b.srl";
    my $why = qx($^X -I$SON $INC -MChalk::CodeGen::Harness::SelfHost -e 'Chalk::CodeGen::Harness::SelfHost::_lower(\@ARGV)' $b.srl $b.ll 2>/dev/null);
    chomp $why;
    return [ $1, _one_line($2) ] if $why =~ /^(VERIFY|LOAD|T2): (.*)/;
    return [ 'T2', "lowering died (exit " . ( $? >> 8 ) . ")" ] if $? || !-s "$b.ll";
    system("timeout 300 llc -filetype=obj -o /dev/null $b.ll > $b.llc 2>&1");
    return [ 'LLC', _one_line( _slurp("$b.llc") ) ] if $?;
    require Chalk::CodeGen::Harness::LLI;
    my $lli  = Chalk::CodeGen::Harness::LLI->path;
    my $got  = qx(timeout 300 $lli $b.ll 2>$b.lerr </dev/null);
    my $lrc  = $? >> 8;
    return ['TAP_SAME'] if $got eq $want;
    return [ 'LLI', "exit $lrc: " . _one_line( ( split /\n/, _slurp("$b.lerr") )[-1] ) ] if $lrc;
    return [ 'TAP_DIFFERS', 'first got: ' . _one_line( ( split /\n/, $got )[0] ) ];
}

# (in a child: the wire verified, then lowered to $ll; prints `STAGE: why` and
# nothing when it wrote $ll)
sub _lower ( $json_file, $ll ) {
    require SoN::Verify;
    require Chalk::Sereal::Decoder;
    my $json = _slurp($json_file);
    my $wire = eval { Chalk::Sereal::Decoder->new->decode($json) } or do { say "LOAD: undecodable wire: $@"; return };
    my ($v) = grep { $_->{graph} eq 'main::__PROGRAM__' } ( eval { SoN::Verify::verify($wire)->{violations} } // [] )->@*;
    do { say "VERIFY: $v->{rule}: $v->{detail}"; return } if $v;
    require Chalk::CodeGen::Pipeline;
    my $select = sub ( $graphs, $mop ) {
        my $g   = $graphs->{'main::__PROGRAM__'} or return ();
        my $ret = $g->returns->[0]              or return ();
        return ( [ 'main::__PROGRAM__', $ret ] );
    };
    my ( $units, undef, undef, $err ) = eval { Chalk::CodeGen::Pipeline->new->run_detail( $json, $select, program_mode => 1 ) };
    $err //= $@ if $@;
    do { say 'LOAD: ', _one_line($err); return } if $err;
    do { say 'LOAD: no program graph with a return'; return } unless @$units;
    my $u = $units->[0];
    do { say 'T2: ', _one_line( $u->{err} // 'lowering failed' ); return } unless $u->{ok};
    open my $o, '>', $ll or die $!;
    print $o $u->{ll};
    close $o;
}

# compare($baseline, $results) -> {passes, gained, lost}: $results holds the
# files run again ({file => [stage, ...]}); a file not run again keeps its
# baseline stage.
sub compare ( $base, $res ) {
    my %now = ( ( map { $_ => $base->{$_}[0] } keys %$base ), ( map { $_ => $res->{$_}[0] } keys %$res ) );
    my $pass = sub ($s) { ( $s // '' ) eq 'TAP_SAME' };
    return {
        passes => scalar( grep { $pass->( $now{$_} ) } keys %now ),
        gained => [ sort grep { $pass->( $now{$_} ) && !$pass->( $base->{$_} && $base->{$_}[0] ) } keys %$res ],
        lost   => [ sort grep { !$pass->( $now{$_} ) && $pass->( $base->{$_} && $base->{$_}[0] ) } keys %$res ],
    };
}

# work_list($baseline) -> the failing files in the order to work on them
# (owner): grouped by blocker (stage and why), the blocker most files share
# first; in a group the fastest file first, a file with no time last.
sub work_list ($base) {
    my @fail = grep { $base->{$_}[0] !~ /^(?:TAP_SAME|SKIP)$/ } keys %$base;
    my $blk  = sub ($f) { "$base->{$f}[0]\t$base->{$f}[1]" };
    my $secs = sub ($f) { my $t = $base->{$f}[3] // -1; $t < 0 ? 9e9 : $t };
    my %n;
    $n{ $blk->($_) }++ for @fail;
    return sort { $n{ $blk->($b) } <=> $n{ $blk->($a) } || $blk->($a) cmp $blk->($b) || $secs->($a) <=> $secs->($b) || $a cmp $b } @fail;
}

# run_order(\@files, $baseline) -> the files, the ones the last baseline took
# longest on first, so no long file starts last and holds the run up alone; a
# file it never timed is taken as the longest.
sub run_order ( $files, $base ) {
    my $secs = sub ($f) { my $t = $base->{$f} ? $base->{$f}[3] // -1 : -1; $t < 0 ? 9e9 : $t };
    return sort { $secs->($b) <=> $secs->($a) || $a cmp $b } @$files;
}

sub read_baseline ( $f = $BASELINE ) {
    my %b;
    open my $h, '<', $f or return {};
    while (<$h>) {
        next if /^#/;
        chomp;
        my ( $file, $stage, $why, $mods, $secs ) = split /\t/;
        $b{$file} = [ $stage, $why // '', $mods // -1, $secs // -1 ];
    }
    return \%b;
}

sub write_baseline ( $b, $f = $BASELINE ) {
    open my $o, '>', $f or die "$f: $!";
    print $o "# file\tstage\twhy\tmodules loaded\tseconds\n";
    print $o join( "\t", $_, $b->{$_}[0], $b->{$_}[1] // '', $b->{$_}[2] // -1, $b->{$_}[3] // -1 ), "\n" for sort keys %$b;
    close $o;
}

1;
