; chalk runtime: Chalk::Impl::ENV
@si_Chalk_Impl_ENV_1 = private unnamed_addr constant [24 x i8] c"Chalk::Impl::ENV::FETCH\00"
@si_Chalk_Impl_ENV_2 = private unnamed_addr constant [17 x i8] c"Chalk::Impl::ENV\00"
@si_Chalk_Impl_ENV_3 = private unnamed_addr constant [61 x i8] c"Unrecognized parameters for \22Chalk::Impl::ENV\22 constructor: \00"
@si_Chalk_Impl_ENV_3.box = private constant %Str { i8* getelementptr ([61 x i8], [61 x i8]* @si_Chalk_Impl_ENV_3, i64 0, i64 0), i64 60, i8 0 }
@si_Chalk_Impl_ENV_4 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_ENV_4.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_ENV_4, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_ENV_5 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_ENV_5.box = private constant %Str { i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_ENV_5, i64 0, i64 0), i64 4, i8 0 }
@si_Chalk_Impl_ENV_6 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_ENV_6.box = private constant %Str { i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_ENV_6, i64 0, i64 0), i64 6, i8 0 }
@si_Chalk_Impl_ENV_7 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_ENV_7.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_ENV_7, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_ENV_8 = private unnamed_addr constant [35 x i8] c" at Chalk::Impl::ENV::new line 6.\0A\00"
define internal %Slot @fi_Chalk_Impl_ENV_FETCH(%Slot %a0, %Slot %a1) {
entry0:
  %v0.s = alloca %HScalar  ; my $key
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  call void @t2_dup(%Slot %a1)
  store %Slot %a1, %Slot* %v0
  %v5 = load %Slot, %Slot* %v0
  %v6.s0 = call %Str @t2_slot_str(%Slot %v5)
  %v6.a0 = call i8* @t2_cstr(%Str %v6.s0)
  %v6.r = call i8* @getenv(i8* %v6.a0)
  %v6 = call %Slot @t2_box_cstr(i8* %v6.r)
  call void @t2_free(i8* %v6.a0)
  call void @t2_drop_read(%Str %v6.s0, %Slot %v5)
  %v7 = load i1, i1* @t2_dying
  br i1 %v7, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v6)
  %v9 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v9)
  ret %Slot %v9
cont2:
  ret %Slot %v6
}

define internal %Slot @fi_Chalk_Impl_ENV_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_Impl_ENV_1, i64 0, i64 0), i64 23)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @fi_Chalk_Impl_ENV_FETCH(%Slot %a0, %Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_ENV___INITFIELDS() {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Array* @t2_new_array()
  %v3 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v2, %Array* %v3)
  %v5 = call %Slot @t2_aref(%Array* %v2)
  %v6 = call %Slot @t2_slot(i8 0, i64 0)
  %v7 = select i1 %v0, %Slot %v5, %Slot %v6
  call void @t2_dup(%Slot %v7)
  ret %Slot %v7
}

define internal %Slot @fi_Chalk_Impl_ENV___INITFIELDS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_ENV___INITFIELDS()
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_ENV_new(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $line
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1.s = alloca %HScalar  ; my $file
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v1.s
  %v1 = getelementptr %HScalar, %HScalar* %v1.s, i32 0, i32 1, i32 0
  %v2.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v2.s
  %v2 = getelementptr %HScalar, %HScalar* %v2.s, i32 0, i32 1, i32 0
  %v3 = load i1, i1* @t2_want
  %v4 = load i1, i1* @t2_void
  %v5 = add i64 0, 0
  %v6 = call %Slot @t2_aget(%Array* %a0, i64 %v5)
  %v7 = add i64 0, 1
  %v8 = call %Array* @t2_args_from(%Array* %a0, i64 %v7)
  %v9 = call %Slot @t2_hnew()
  call void @t2_dup(%Slot %v9)
  call void @t2_hfroma(%Slot %v9, %Array* %v8)
  %v12 = call %Slot @t2_hnew()
  %v13 = call %Str @t2_str(i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_ENV_2, i64 0, i64 0), i64 16)
  call void @t2_dup(%Slot %v12)
  %v15 = call %Slot @t2_bless(%Slot %v12, %Str %v13)
  call void @t2_dup(%Slot %v15)
  store %Slot %v15, %Slot* %v2
  %v18 = add i64 0, 0
  %v19 = call %Array* @t2_caller(i64 %v18)
  %v20 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v20, %Array* %v19)
  %v22 = add i64 0, 1
  %v23 = call %Slot @t2_aget(%Array* %v20, i64 %v22)
  call void @t2_dup(%Slot %v23)
  store %Slot %v23, %Slot* %v1
  %v26 = add i64 0, 2
  %v27 = call %Slot @t2_aget(%Array* %v20, i64 %v26)
  call void @t2_dup(%Slot %v27)
  store %Slot %v27, %Slot* %v0
  %v30 = load %Slot, %Slot* %v2
  %v31 = add i1 0, 0
  %v32 = add i1 0, 1
  store i1 %v31, i1* @t2_want
  store i1 %v32, i1* @t2_void
  %v34 = call %Slot @fi_Chalk_Impl_ENV___INITFIELDS()
  call void @t2_drop(%Slot %v34)
  %v36 = load i1, i1* @t2_dying
  br i1 %v36, label %unwind1, label %cont2
unwind1:
  %v37 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v37)
  ret %Slot %v37
cont2:
  call void @t2_dup(%Slot %v9)
  %v40 = call i64 @t2_hcount(%Slot %v9)
  %v41 = call i1 @t2_truth_i64(i64 %v40)
  br i1 %v41, label %then3, label %else5
then3:
  %v42 = call %Str @t2_str(i8* getelementptr ([61 x i8], [61 x i8]* @si_Chalk_Impl_ENV_3, i64 0, i64 0), i64 60)
  call void @t2_dup(%Slot %v9)
  %v44 = call %Array* @t2_hkeys(%Slot %v9)
  %v45 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_ENV_4, i64 0, i64 0), i64 2)
  %v46 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_ENV_4.box to i64))
  %v47 = call %Slot @t2_join_s(%Slot %v46, %Array* %v44)
  %v48 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_ENV_3.box to i64))
  %v49 = call %Slot @t2_concat_s(%Slot %v48, %Slot %v47)
  call void @t2_drop(%Slot %v47)
  %v51 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_ENV_5, i64 0, i64 0), i64 4)
  %v52 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_ENV_5.box to i64))
  %v53 = call %Slot @t2_concat_s(%Slot %v49, %Slot %v52)
  call void @t2_drop(%Slot %v49)
  %v55 = load %Slot, %Slot* %v1
  %v56 = call %Slot @t2_concat_s(%Slot %v53, %Slot %v55)
  call void @t2_drop(%Slot %v53)
  %v58 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_ENV_6, i64 0, i64 0), i64 6)
  %v59 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_ENV_6.box to i64))
  %v60 = call %Slot @t2_concat_s(%Slot %v56, %Slot %v59)
  call void @t2_drop(%Slot %v56)
  %v62 = load %Slot, %Slot* %v0
  %v63 = call %Slot @t2_concat_s(%Slot %v60, %Slot %v62)
  call void @t2_drop(%Slot %v60)
  %v65 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_ENV_7, i64 0, i64 0), i64 2)
  %v66 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_ENV_7.box to i64))
  %v67 = call %Slot @t2_concat_s(%Slot %v63, %Slot %v66)
  call void @t2_drop(%Slot %v63)
  %v69 = call %Str @t2_slot_ustr_own(%Slot %v67)
  call void @t2_drop(%Slot %v67)
  %v71 = call %Str @t2_str(i8* getelementptr ([35 x i8], [35 x i8]* @si_Chalk_Impl_ENV_8, i64 0, i64 0), i64 34)
  %v72 = call %Str @t2_die_msg(%Str %v69, %Str %v71)
  call void @t2_drop_str(%Str %v69)
  call void @t2_die_unwind(%Str %v72)
  %v75 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v75)
  ret %Slot %v75
dead4:
  unreachable
else5:
  br label %join6
join6:
  %v77 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v77)
  ret %Slot %v77
}

define internal %Slot @fi_Chalk_Impl_ENV_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_ENV_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::Impl::Hash
@si_Chalk_Impl_Hash_1 = private unnamed_addr constant [25 x i8] c"Chalk::Impl::Hash::%pair\00"
@si_Chalk_Impl_Hash_2 = private unnamed_addr constant [28 x i8] c"Chalk::Impl::Hash::@pending\00"
@si_Chalk_Impl_Hash_3 = private unnamed_addr constant [26 x i8] c"Chalk::Impl::Hash::DELETE\00"
@si_Chalk_Impl_Hash_4 = private unnamed_addr constant [26 x i8] c"Chalk::Impl::Hash::EXISTS\00"
@si_Chalk_Impl_Hash_5 = private unnamed_addr constant [25 x i8] c"Chalk::Impl::Hash::FETCH\00"
@si_Chalk_Impl_Hash_6 = private unnamed_addr constant [27 x i8] c"Chalk::Impl::Hash::NEXTKEY\00"
@si_Chalk_Impl_Hash_7 = private unnamed_addr constant [25 x i8] c"Chalk::Impl::Hash::STORE\00"
@si_Chalk_Impl_Hash_8 = private unnamed_addr constant [18 x i8] c"Chalk::Impl::Hash\00"
@si_Chalk_Impl_Hash_9 = private unnamed_addr constant [62 x i8] c"Unrecognized parameters for \22Chalk::Impl::Hash\22 constructor: \00"
@si_Chalk_Impl_Hash_9.box = private constant %Str { i8* getelementptr ([62 x i8], [62 x i8]* @si_Chalk_Impl_Hash_9, i64 0, i64 0), i64 61, i8 0 }
@si_Chalk_Impl_Hash_10 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_Hash_10.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_Hash_10, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_Hash_11 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_Hash_11.box = private constant %Str { i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_Hash_11, i64 0, i64 0), i64 4, i8 0 }
@si_Chalk_Impl_Hash_12 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_Hash_12.box = private constant %Str { i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_Hash_12, i64 0, i64 0), i64 6, i8 0 }
@si_Chalk_Impl_Hash_13 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_Hash_13.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_Hash_13, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_Hash_14 = private unnamed_addr constant [36 x i8] c" at Chalk::Impl::Hash::new line 6.\0A\00"
define internal %Slot @fi_Chalk_Impl_Hash_CLEAR(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Array* @t2_new_array()
  %v3 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_Hash_1, i64 0, i64 0), i64 24)
  %v4 = call %Slot @t2_hget(%Slot %a0, %Str %v3)
  call void @t2_dup(%Slot %v4)
  call void @t2_hassign(%Slot %v4, %Array* %v2)
  %v7 = call %Array* @t2_new_array()
  %v8 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_Hash_2, i64 0, i64 0), i64 27)
  %v9 = call %Slot @t2_hget(%Slot %a0, %Str %v8)
  call void @t2_dup(%Slot %v9)
  %v11 = call %Array* @t2_aderef(%Slot %v9)
  call void @t2_aassign(%Array* %v11, %Array* %v7)
  %v13 = call %Array* @t2_new_array()
  %v14 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v13, %Array* %v14)
  %v16 = call %Slot @t2_aref(%Array* %v13)
  %v17 = call %Slot @t2_slot(i8 0, i64 0)
  %v18 = select i1 %v0, %Slot %v16, %Slot %v17
  call void @t2_dup(%Slot %v18)
  ret %Slot %v18
}

define internal %Slot @fi_Chalk_Impl_Hash_CLEAR_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @fi_Chalk_Impl_Hash_CLEAR(%Slot %a0)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_Hash_DELETE(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_Hash_1, i64 0, i64 0), i64 24)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call %Str @t2_slot_key(%Slot %a1)
  %v5 = call %Slot @t2_hdelete(%Slot %v3, %Str %v4)
  call void @t2_drop_str(%Str %v4)
  call void @t2_dup(%Slot %v5)
  ret %Slot %v5
}

define internal %Slot @fi_Chalk_Impl_Hash_DELETE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([26 x i8], [26 x i8]* @si_Chalk_Impl_Hash_3, i64 0, i64 0), i64 25)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @fi_Chalk_Impl_Hash_DELETE(%Slot %a0, %Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_Hash_EXISTS(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_Hash_1, i64 0, i64 0), i64 24)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call %Str @t2_slot_key(%Slot %a1)
  %v5 = call i1 @t2_hexists(%Slot %v3, %Str %v4)
  call void @t2_drop_str(%Str %v4)
  %v7 = call %Slot @t2_box_bool(i1 %v5)
  ret %Slot %v7
}

define internal %Slot @fi_Chalk_Impl_Hash_EXISTS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([26 x i8], [26 x i8]* @si_Chalk_Impl_Hash_4, i64 0, i64 0), i64 25)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @fi_Chalk_Impl_Hash_EXISTS(%Slot %a0, %Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_Hash_FETCH(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_Hash_1, i64 0, i64 0), i64 24)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call %Str @t2_slot_key(%Slot %a1)
  %v5 = call %Slot @t2_hget(%Slot %v3, %Str %v4)
  call void @t2_drop_str(%Str %v4)
  call void @t2_dup(%Slot %v5)
  ret %Slot %v5
}

define internal %Slot @fi_Chalk_Impl_Hash_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_Hash_5, i64 0, i64 0), i64 24)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @fi_Chalk_Impl_Hash_FETCH(%Slot %a0, %Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_Hash_FIRSTKEY(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Array* @t2_new_array()
  %v3 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_Hash_1, i64 0, i64 0), i64 24)
  %v4 = call %Slot @t2_hget(%Slot %a0, %Str %v3)
  call void @t2_dup(%Slot %v4)
  %v6 = call %Array* @t2_hkeys(%Slot %v4)
  call void @t2_aappend(%Array* %v2, %Array* %v6)
  %v8 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_Hash_2, i64 0, i64 0), i64 27)
  %v9 = call %Slot @t2_hget(%Slot %a0, %Str %v8)
  call void @t2_dup(%Slot %v9)
  %v11 = call %Array* @t2_aderef(%Slot %v9)
  call void @t2_aassign(%Array* %v11, %Array* %v2)
  %v13 = call %Slot @t2_ashift(%Array* %v11)
  call void @t2_dup(%Slot %v13)
  ret %Slot %v13
}

define internal %Slot @fi_Chalk_Impl_Hash_FIRSTKEY_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @fi_Chalk_Impl_Hash_FIRSTKEY(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_Hash_NEXTKEY(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_Hash_2, i64 0, i64 0), i64 27)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  call void @t2_dup(%Slot %v3)
  %v5 = call %Array* @t2_aderef(%Slot %v3)
  %v6 = call %Slot @t2_ashift(%Array* %v5)
  call void @t2_dup(%Slot %v6)
  ret %Slot %v6
}

define internal %Slot @fi_Chalk_Impl_Hash_NEXTKEY_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_Impl_Hash_6, i64 0, i64 0), i64 26)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @fi_Chalk_Impl_Hash_NEXTKEY(%Slot %a0, %Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_Hash_STORE(%Slot %a0, %Slot %a1, %Slot %a2) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_slot_key(%Slot %a1)
  %v3 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_Hash_1, i64 0, i64 0), i64 24)
  %v4 = call %Slot @t2_hget(%Slot %a0, %Str %v3)
  call void @t2_dup(%Slot %a2)
  call void @t2_hset(%Slot %v4, %Str %v2, %Slot %a2)
  call void @t2_drop_str(%Str %v2)
  %v8 = call %Array* @t2_new_array()
  %v9 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v8, %Array* %v9)
  %v11 = call %Slot @t2_aref(%Array* %v8)
  %v12 = call %Slot @t2_slot(i8 0, i64 0)
  %v13 = select i1 %v0, %Slot %v11, %Slot %v12
  call void @t2_dup(%Slot %v13)
  ret %Slot %v13
}

define internal %Slot @fi_Chalk_Impl_Hash_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 2, i64 2, i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_Hash_7, i64 0, i64 0), i64 24)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %a2 = call %Slot @t2_aget(%Array* %args, i64 2)
  %r = call %Slot @fi_Chalk_Impl_Hash_STORE(%Slot %a0, %Slot %a1, %Slot %a2)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_Hash___INITFIELDS(%Slot %a0, %Slot %a1, %Slot %a2, %Slot %a3) {
entry0:
  %v0.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  %v3 = call %Array* @t2_new_array()
  call void @t2_dup(%Slot %a0)
  call void @t2_apush(%Array* %v3, %Slot %a0)
  call void @t2_dup(%Slot %a1)
  call void @t2_apush(%Array* %v3, %Slot %a1)
  call void @t2_dup(%Slot %a2)
  call void @t2_apush(%Array* %v3, %Slot %a2)
  call void @t2_dup(%Slot %a3)
  call void @t2_apush(%Array* %v3, %Slot %a3)
  %v12 = add i64 0, 0
  %v13 = call %Slot @t2_aget(%Array* %v3, i64 %v12)
  call void @t2_dup(%Slot %v13)
  store %Slot %v13, %Slot* %v0
  %v16 = add i64 0, 1
  %v17 = call %Slot @t2_aget(%Array* %v3, i64 %v16)
  %v18 = add i64 0, 2
  %v19 = call %Slot @t2_aget(%Array* %v3, i64 %v18)
  %v20 = add i64 0, 3
  %v21 = call %Slot @t2_aget(%Array* %v3, i64 %v20)
  %v22 = call %Slot @t2_hnew()
  %v23 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_Hash_1, i64 0, i64 0), i64 24)
  call void @t2_dup(%Slot %v22)
  call void @t2_hset(%Slot %v13, %Str %v23, %Slot %v22)
  %v26 = call %Array* @t2_new_array()
  %v27 = call %Slot @t2_aref(%Array* %v26)
  %v28 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_Hash_2, i64 0, i64 0), i64 27)
  call void @t2_dup(%Slot %v27)
  call void @t2_hset(%Slot %v13, %Str %v28, %Slot %v27)
  %v31 = call %Array* @t2_new_array()
  %v32 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v31, %Array* %v32)
  %v34 = call %Slot @t2_aref(%Array* %v31)
  %v35 = call %Slot @t2_slot(i8 0, i64 0)
  %v36 = select i1 %v1, %Slot %v34, %Slot %v35
  call void @t2_dup(%Slot %v36)
  ret %Slot %v36
}

define internal %Slot @fi_Chalk_Impl_Hash___INITFIELDS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %a2 = call %Slot @t2_aget(%Array* %args, i64 2)
  %a3 = call %Slot @t2_aget(%Array* %args, i64 3)
  %r = call %Slot @fi_Chalk_Impl_Hash___INITFIELDS(%Slot %a0, %Slot %a1, %Slot %a2, %Slot %a3)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_Hash_new(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $line
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1.s = alloca %HScalar  ; my $file
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v1.s
  %v1 = getelementptr %HScalar, %HScalar* %v1.s, i32 0, i32 1, i32 0
  %v2.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v2.s
  %v2 = getelementptr %HScalar, %HScalar* %v2.s, i32 0, i32 1, i32 0
  %v3 = load i1, i1* @t2_want
  %v4 = load i1, i1* @t2_void
  %v5 = add i64 0, 0
  %v6 = call %Slot @t2_aget(%Array* %a0, i64 %v5)
  %v7 = add i64 0, 1
  %v8 = call %Array* @t2_args_from(%Array* %a0, i64 %v7)
  %v9 = call %Slot @t2_hnew()
  call void @t2_dup(%Slot %v9)
  call void @t2_hfroma(%Slot %v9, %Array* %v8)
  %v12 = call %Slot @t2_hnew()
  %v13 = call %Str @t2_str(i8* getelementptr ([18 x i8], [18 x i8]* @si_Chalk_Impl_Hash_8, i64 0, i64 0), i64 17)
  call void @t2_dup(%Slot %v12)
  %v15 = call %Slot @t2_bless(%Slot %v12, %Str %v13)
  call void @t2_dup(%Slot %v15)
  store %Slot %v15, %Slot* %v2
  %v18 = add i64 0, 0
  %v19 = call %Array* @t2_caller(i64 %v18)
  %v20 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v20, %Array* %v19)
  %v22 = add i64 0, 1
  %v23 = call %Slot @t2_aget(%Array* %v20, i64 %v22)
  call void @t2_dup(%Slot %v23)
  store %Slot %v23, %Slot* %v1
  %v26 = add i64 0, 2
  %v27 = call %Slot @t2_aget(%Array* %v20, i64 %v26)
  call void @t2_dup(%Slot %v27)
  store %Slot %v27, %Slot* %v0
  %v30 = load %Slot, %Slot* %v2
  %v31 = add i1 0, 0
  %v32 = add i1 0, 1
  store i1 %v31, i1* @t2_want
  store i1 %v32, i1* @t2_void
  %v34 = call %Slot @fi_Chalk_Impl_Hash___INITFIELDS(%Slot %v30, %Slot %v9, %Slot %v23, %Slot %v27)
  call void @t2_drop(%Slot %v34)
  %v36 = load i1, i1* @t2_dying
  br i1 %v36, label %unwind1, label %cont2
unwind1:
  %v37 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v37)
  ret %Slot %v37
cont2:
  call void @t2_dup(%Slot %v9)
  %v40 = call i64 @t2_hcount(%Slot %v9)
  %v41 = call i1 @t2_truth_i64(i64 %v40)
  br i1 %v41, label %then3, label %else5
then3:
  %v42 = call %Str @t2_str(i8* getelementptr ([62 x i8], [62 x i8]* @si_Chalk_Impl_Hash_9, i64 0, i64 0), i64 61)
  call void @t2_dup(%Slot %v9)
  %v44 = call %Array* @t2_hkeys(%Slot %v9)
  %v45 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_Hash_10, i64 0, i64 0), i64 2)
  %v46 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_Hash_10.box to i64))
  %v47 = call %Slot @t2_join_s(%Slot %v46, %Array* %v44)
  %v48 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_Hash_9.box to i64))
  %v49 = call %Slot @t2_concat_s(%Slot %v48, %Slot %v47)
  call void @t2_drop(%Slot %v47)
  %v51 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_Hash_11, i64 0, i64 0), i64 4)
  %v52 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_Hash_11.box to i64))
  %v53 = call %Slot @t2_concat_s(%Slot %v49, %Slot %v52)
  call void @t2_drop(%Slot %v49)
  %v55 = load %Slot, %Slot* %v1
  %v56 = call %Slot @t2_concat_s(%Slot %v53, %Slot %v55)
  call void @t2_drop(%Slot %v53)
  %v58 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_Hash_12, i64 0, i64 0), i64 6)
  %v59 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_Hash_12.box to i64))
  %v60 = call %Slot @t2_concat_s(%Slot %v56, %Slot %v59)
  call void @t2_drop(%Slot %v56)
  %v62 = load %Slot, %Slot* %v0
  %v63 = call %Slot @t2_concat_s(%Slot %v60, %Slot %v62)
  call void @t2_drop(%Slot %v60)
  %v65 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_Hash_13, i64 0, i64 0), i64 2)
  %v66 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_Hash_13.box to i64))
  %v67 = call %Slot @t2_concat_s(%Slot %v63, %Slot %v66)
  call void @t2_drop(%Slot %v63)
  %v69 = call %Str @t2_slot_ustr_own(%Slot %v67)
  call void @t2_drop(%Slot %v67)
  %v71 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_Impl_Hash_14, i64 0, i64 0), i64 35)
  %v72 = call %Str @t2_die_msg(%Str %v69, %Str %v71)
  call void @t2_drop_str(%Str %v69)
  call void @t2_die_unwind(%Str %v72)
  %v75 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v75)
  ret %Slot %v75
dead4:
  unreachable
else5:
  br label %join6
join6:
  %v77 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v77)
  ret %Slot %v77
}

define internal %Slot @fi_Chalk_Impl_Hash_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_Hash_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::Impl::INC
@si_Chalk_Impl_INC_1 = private unnamed_addr constant [25 x i8] c"Chalk::Impl::INC::refuse\00"
@si_Chalk_Impl_INC_2 = private unnamed_addr constant [29 x i8] c"chalk: refused at run time: \00"
@si_Chalk_Impl_INC_2.box = private constant %Str { i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_Impl_INC_2, i64 0, i64 0), i64 28, i8 0 }
@si_Chalk_Impl_INC_3 = private unnamed_addr constant [2 x i8] c"\0A\00"
@si_Chalk_Impl_INC_3.box = private constant %Str { i8* getelementptr ([2 x i8], [2 x i8]* @si_Chalk_Impl_INC_3, i64 0, i64 0), i64 1, i8 0 }
@si_Chalk_Impl_INC_4 = private unnamed_addr constant [31 x i8] c"%INC emptied or assigned whole\00"
@si_Chalk_Impl_INC_4.box = private constant %Str { i8* getelementptr ([31 x i8], [31 x i8]* @si_Chalk_Impl_INC_4, i64 0, i64 0), i64 30, i8 0 }
@si_Chalk_Impl_INC_5 = private unnamed_addr constant [25 x i8] c"Chalk::Impl::INC::DELETE\00"
@si_Chalk_Impl_INC_6 = private unnamed_addr constant [24 x i8] c"a delete from %INC (of \00"
@si_Chalk_Impl_INC_6.box = private constant %Str { i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_Impl_INC_6, i64 0, i64 0), i64 23, i8 0 }
@si_Chalk_Impl_INC_7 = private unnamed_addr constant [17 x i8] c": a load undone)\00"
@si_Chalk_Impl_INC_7.box = private constant %Str { i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_INC_7, i64 0, i64 0), i64 16, i8 0 }
@si_Chalk_Impl_INC_8 = private unnamed_addr constant [25 x i8] c"Chalk::Impl::INC::EXISTS\00"
@si_Chalk_Impl_INC_9 = private unnamed_addr constant [28 x i8] c"Chalk::Impl::INC::%registry\00"
@si_Chalk_Impl_INC_10 = private unnamed_addr constant [25 x i8] c"Chalk::Impl::INC::$whole\00"
@si_Chalk_Impl_INC_11 = private unnamed_addr constant [9 x i8] c"whether \00"
@si_Chalk_Impl_INC_11.box = private constant %Str { i8* getelementptr ([9 x i8], [9 x i8]* @si_Chalk_Impl_INC_11, i64 0, i64 0), i64 8, i8 0 }
@si_Chalk_Impl_INC_12 = private unnamed_addr constant [55 x i8] c" is in %INC (a module chalk did not see loaded may be)\00"
@si_Chalk_Impl_INC_12.box = private constant %Str { i8* getelementptr ([55 x i8], [55 x i8]* @si_Chalk_Impl_INC_12, i64 0, i64 0), i64 54, i8 0 }
@si_Chalk_Impl_INC_13 = private unnamed_addr constant [24 x i8] c"Chalk::Impl::INC::FETCH\00"
@si_Chalk_Impl_INC_14 = private unnamed_addr constant [64 x i8] c"the keys of %INC (which modules perl loaded is not all chalk's)\00"
@si_Chalk_Impl_INC_14.box = private constant %Str { i8* getelementptr ([64 x i8], [64 x i8]* @si_Chalk_Impl_INC_14, i64 0, i64 0), i64 63, i8 0 }
@si_Chalk_Impl_INC_15 = private unnamed_addr constant [26 x i8] c"Chalk::Impl::INC::NEXTKEY\00"
@si_Chalk_Impl_INC_16 = private unnamed_addr constant [24 x i8] c"Chalk::Impl::INC::STORE\00"
@si_Chalk_Impl_INC_17 = private unnamed_addr constant [23 x i8] c"a store into %INC (of \00"
@si_Chalk_Impl_INC_17.box = private constant %Str { i8* getelementptr ([23 x i8], [23 x i8]* @si_Chalk_Impl_INC_17, i64 0, i64 0), i64 22, i8 0 }
@si_Chalk_Impl_INC_18 = private unnamed_addr constant [16 x i8] c": a load faked)\00"
@si_Chalk_Impl_INC_18.box = private constant %Str { i8* getelementptr ([16 x i8], [16 x i8]* @si_Chalk_Impl_INC_18, i64 0, i64 0), i64 15, i8 0 }
@si_Chalk_Impl_INC_19 = private unnamed_addr constant [24 x i8] c"Chalk::Impl::INC::enter\00"
@si_Chalk_Impl_INC_20 = private unnamed_addr constant [17 x i8] c"Chalk::Impl::INC\00"
@si_Chalk_Impl_INC_21 = private unnamed_addr constant [6 x i8] c"whole\00"
@si_Chalk_Impl_INC_22 = private unnamed_addr constant [77 x i8] c"Required parameter 'whole' is missing for \22Chalk::Impl::INC\22 constructor at \00"
@si_Chalk_Impl_INC_22.box = private constant %Str { i8* getelementptr ([77 x i8], [77 x i8]* @si_Chalk_Impl_INC_22, i64 0, i64 0), i64 76, i8 0 }
@si_Chalk_Impl_INC_23 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_INC_23.box = private constant %Str { i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_INC_23, i64 0, i64 0), i64 6, i8 0 }
@si_Chalk_Impl_INC_24 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_INC_24.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_INC_24, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_INC_25 = private unnamed_addr constant [44 x i8] c" at Chalk::Impl::INC::__INITFIELDS line 3.\0A\00"
@si_Chalk_Impl_INC_26 = private unnamed_addr constant [7 x i8] c"loaded\00"
@si_Chalk_Impl_INC_27 = private unnamed_addr constant [26 x i8] c"Chalk::Impl::INC::$loaded\00"
@si_Chalk_Impl_INC_28 = private unnamed_addr constant [61 x i8] c"Unrecognized parameters for \22Chalk::Impl::INC\22 constructor: \00"
@si_Chalk_Impl_INC_28.box = private constant %Str { i8* getelementptr ([61 x i8], [61 x i8]* @si_Chalk_Impl_INC_28, i64 0, i64 0), i64 60, i8 0 }
@si_Chalk_Impl_INC_29 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_INC_29.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_INC_29, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_INC_30 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_INC_30.box = private constant %Str { i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_INC_30, i64 0, i64 0), i64 4, i8 0 }
@si_Chalk_Impl_INC_31 = private unnamed_addr constant [35 x i8] c" at Chalk::Impl::INC::new line 6.\0A\00"
define internal %Slot @fi_Chalk_Impl_INC_CLEAR(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([31 x i8], [31 x i8]* @si_Chalk_Impl_INC_4, i64 0, i64 0), i64 30)
  %v3 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_4.box to i64))
  %v4 = call %Slot @fi_Chalk_Impl_INC_refuse(%Slot %v3)
  %v5 = load i1, i1* @t2_dying
  br i1 %v5, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v4)
  %v7 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v7)
  ret %Slot %v7
cont2:
  ret %Slot %v4
}

define internal %Slot @fi_Chalk_Impl_INC_CLEAR_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @fi_Chalk_Impl_INC_CLEAR(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_INC_DELETE(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_Impl_INC_6, i64 0, i64 0), i64 23)
  %v3 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_6.box to i64))
  %v4 = call %Slot @t2_concat_s(%Slot %v3, %Slot %a1)
  %v5 = call %Str @t2_str(i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_INC_7, i64 0, i64 0), i64 16)
  %v6 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_7.box to i64))
  %v7 = call %Slot @t2_concat_s(%Slot %v4, %Slot %v6)
  call void @t2_drop(%Slot %v4)
  %v9 = call %Slot @fi_Chalk_Impl_INC_refuse(%Slot %v7)
  call void @t2_drop(%Slot %v7)
  %v11 = load i1, i1* @t2_dying
  br i1 %v11, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v9)
  %v13 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v13)
  ret %Slot %v13
cont2:
  ret %Slot %v9
}

define internal %Slot @fi_Chalk_Impl_INC_DELETE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_INC_5, i64 0, i64 0), i64 24)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @fi_Chalk_Impl_INC_DELETE(%Slot %a0, %Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_INC_EXISTS(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_INC_9, i64 0, i64 0), i64 27)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call %Str @t2_slot_key(%Slot %a1)
  %v5 = call i1 @t2_hexists(%Slot %v3, %Str %v4)
  call void @t2_drop_str(%Str %v4)
  br i1 %v5, label %then1, label %else2
then1:
  %v7 = add i1 0, 1
  %v8 = call %Slot @t2_box_bool(i1 %v7)
  %v9 = call %Array* @t2_new_array()
  call void @t2_dup(%Slot %v8)
  call void @t2_apush(%Array* %v9, %Slot %v8)
  %v12 = call %Slot @t2_aref(%Array* %v9)
  %v13 = select i1 %v0, %Slot %v12, %Slot %v8
  call void @t2_dup(%Slot %v13)
  call void @t2_drop(%Slot %v8)
  br label %join8
else2:
  %v16 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_INC_10, i64 0, i64 0), i64 24)
  %v17 = call %Slot @t2_hget(%Slot %a0, %Str %v16)
  %v18 = call i1 @t2_truth_slot(%Slot %v17)
  br i1 %v18, label %then3, label %else4
then3:
  %v19 = add i1 0, 0
  %v20 = call %Slot @t2_box_bool(i1 %v19)
  %v21 = call %Array* @t2_new_array()
  call void @t2_dup(%Slot %v20)
  call void @t2_apush(%Array* %v21, %Slot %v20)
  %v24 = call %Slot @t2_aref(%Array* %v21)
  %v25 = select i1 %v0, %Slot %v24, %Slot %v20
  call void @t2_dup(%Slot %v25)
  call void @t2_drop(%Slot %v20)
  br label %join7
else4:
  %v28 = call %Str @t2_str(i8* getelementptr ([9 x i8], [9 x i8]* @si_Chalk_Impl_INC_11, i64 0, i64 0), i64 8)
  %v29 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_11.box to i64))
  %v30 = call %Slot @t2_concat_s(%Slot %v29, %Slot %a1)
  %v31 = call %Str @t2_str(i8* getelementptr ([55 x i8], [55 x i8]* @si_Chalk_Impl_INC_12, i64 0, i64 0), i64 54)
  %v32 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_12.box to i64))
  %v33 = call %Slot @t2_concat_s(%Slot %v30, %Slot %v32)
  call void @t2_drop(%Slot %v30)
  %v35 = call %Slot @fi_Chalk_Impl_INC_refuse(%Slot %v33)
  call void @t2_drop(%Slot %v33)
  %v37 = load i1, i1* @t2_dying
  br i1 %v37, label %unwind5, label %cont6
unwind5:
  call void @t2_drop(%Slot %v35)
  %v39 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v39)
  ret %Slot %v39
cont6:
  %v41 = call %Array* @t2_new_array()
  call void @t2_dup(%Slot %v35)
  call void @t2_apush(%Array* %v41, %Slot %v35)
  %v44 = call %Slot @t2_aref(%Array* %v41)
  %v45 = select i1 %v0, %Slot %v44, %Slot %v35
  call void @t2_dup(%Slot %v45)
  call void @t2_drop(%Slot %v35)
  br label %join7
join7:
  %v48 = phi %Slot [ %v25, %then3 ], [ %v45, %cont6 ]
  br label %join8
join8:
  %v49 = phi %Slot [ %v13, %then1 ], [ %v48, %join7 ]
  ret %Slot %v49
}

define internal %Slot @fi_Chalk_Impl_INC_EXISTS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_INC_8, i64 0, i64 0), i64 24)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @fi_Chalk_Impl_INC_EXISTS(%Slot %a0, %Slot %a1)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_INC_FETCH(%Slot %a0, %Slot %a1) {
entry0:
  %v0.s = alloca %HScalar  ; my $key
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  call void @t2_dup(%Slot %a1)
  store %Slot %a1, %Slot* %v0
  %v5 = load %Slot, %Slot* %v0
  %v6 = add i1 0, 0
  %v7 = add i1 0, 0
  store i1 %v6, i1* @t2_want
  store i1 %v7, i1* @t2_void
  %v9 = call %Slot @fi_Chalk_Impl_INC_EXISTS(%Slot %a0, %Slot %v5)
  %v10 = load i1, i1* @t2_dying
  br i1 %v10, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v9)
  %v12 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v12)
  ret %Slot %v12
cont2:
  %v14 = call i1 @t2_truth_slot(%Slot %v9)
  call void @t2_drop(%Slot %v9)
  br i1 %v14, label %then3, label %else4
then3:
  %v16 = add i64 0, 1
  %v17 = call %Slot @t2_box_i64(i64 %v16)
  br label %join5
else4:
  %v18 = call %Slot @t2_slot(i8 0, i64 0)
  br label %join5
join5:
  %v19 = phi %Slot [ %v17, %then3 ], [ %v18, %else4 ]
  call void @t2_dup(%Slot %v19)
  ret %Slot %v19
}

define internal %Slot @fi_Chalk_Impl_INC_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_Impl_INC_13, i64 0, i64 0), i64 23)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @fi_Chalk_Impl_INC_FETCH(%Slot %a0, %Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_INC_FIRSTKEY(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([64 x i8], [64 x i8]* @si_Chalk_Impl_INC_14, i64 0, i64 0), i64 63)
  %v3 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_14.box to i64))
  %v4 = call %Slot @fi_Chalk_Impl_INC_refuse(%Slot %v3)
  %v5 = load i1, i1* @t2_dying
  br i1 %v5, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v4)
  %v7 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v7)
  ret %Slot %v7
cont2:
  ret %Slot %v4
}

define internal %Slot @fi_Chalk_Impl_INC_FIRSTKEY_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @fi_Chalk_Impl_INC_FIRSTKEY(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_INC_NEXTKEY(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([64 x i8], [64 x i8]* @si_Chalk_Impl_INC_14, i64 0, i64 0), i64 63)
  %v3 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_14.box to i64))
  %v4 = call %Slot @fi_Chalk_Impl_INC_refuse(%Slot %v3)
  %v5 = load i1, i1* @t2_dying
  br i1 %v5, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v4)
  %v7 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v7)
  ret %Slot %v7
cont2:
  ret %Slot %v4
}

define internal %Slot @fi_Chalk_Impl_INC_NEXTKEY_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([26 x i8], [26 x i8]* @si_Chalk_Impl_INC_15, i64 0, i64 0), i64 25)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @fi_Chalk_Impl_INC_NEXTKEY(%Slot %a0, %Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_INC_STORE(%Slot %a0, %Slot %a1, %Slot %a2) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([23 x i8], [23 x i8]* @si_Chalk_Impl_INC_17, i64 0, i64 0), i64 22)
  %v3 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_17.box to i64))
  %v4 = call %Slot @t2_concat_s(%Slot %v3, %Slot %a1)
  %v5 = call %Str @t2_str(i8* getelementptr ([16 x i8], [16 x i8]* @si_Chalk_Impl_INC_18, i64 0, i64 0), i64 15)
  %v6 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_18.box to i64))
  %v7 = call %Slot @t2_concat_s(%Slot %v4, %Slot %v6)
  call void @t2_drop(%Slot %v4)
  %v9 = call %Slot @fi_Chalk_Impl_INC_refuse(%Slot %v7)
  call void @t2_drop(%Slot %v7)
  %v11 = load i1, i1* @t2_dying
  br i1 %v11, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v9)
  %v13 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v13)
  ret %Slot %v13
cont2:
  ret %Slot %v9
}

define internal %Slot @fi_Chalk_Impl_INC_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 2, i64 2, i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_Impl_INC_16, i64 0, i64 0), i64 23)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %a2 = call %Slot @t2_aget(%Array* %args, i64 2)
  %r = call %Slot @fi_Chalk_Impl_INC_STORE(%Slot %a0, %Slot %a1, %Slot %a2)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_INC___DEFAULT_1(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Array* @t2_new_array()
  %v3 = call %Slot @t2_aref(%Array* %v2)
  call void @t2_dup(%Slot %v3)
  ret %Slot %v3
}

define internal %Slot @fi_Chalk_Impl_INC___DEFAULT_1_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @fi_Chalk_Impl_INC___DEFAULT_1(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_INC___DEFAULT_2(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([26 x i8], [26 x i8]* @si_Chalk_Impl_INC_27, i64 0, i64 0), i64 25)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  call void @t2_dup(%Slot %v3)
  %v5 = call %Array* @t2_aderef(%Slot %v3)
  %v6 = call %Array* @t2_new_array()
  %v7 = add i64 0, 0
  br label %loop1
loop1:
  %v8 = phi %Array* [ %v6, %entry0 ], [ %v8, %body2 ]
  %v9 = phi i64 [ %v7, %entry0 ], [ %v19, %body2 ]
  %v10 = call i64 @t2_alen(%Array* %v5)
  %v11 = icmp sgt i64 %v10, %v9
  br i1 %v11, label %body2, label %exit3
body2:
  %v12 = call %Slot @t2_aget(%Array* %v5, i64 %v9)
  call void @t2_dup(%Slot %v12)
  call void @t2_apush(%Array* %v8, %Slot %v12)
  %v15 = add i1 0, 1
  %v16 = call %Slot @t2_box_bool(i1 %v15)
  call void @t2_apush(%Array* %v8, %Slot %v16)
  %v18 = add i64 0, 1
  %v19 = add i64 %v9, %v18
  br label %loop1
exit3:
  %v20 = call %Array* @t2_new_array()
  %v21 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v21, %Array* %v8)
  call void @t2_aappend(%Array* %v20, %Array* %v21)
  %v24 = call %Slot @t2_aref(%Array* %v20)
  call void @t2_dup(%Slot %v24)
  ret %Slot %v24
}

define internal %Slot @fi_Chalk_Impl_INC___DEFAULT_2_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @fi_Chalk_Impl_INC___DEFAULT_2(%Slot %a0)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_INC___INITFIELDS(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  %v3 = add i64 0, 3
  %v4 = call %Slot @t2_aget(%Array* %a0, i64 %v3)
  %v5 = add i64 0, 2
  %v6 = call %Slot @t2_aget(%Array* %a0, i64 %v5)
  %v7 = add i64 0, 1
  %v8 = call %Slot @t2_aget(%Array* %a0, i64 %v7)
  %v9 = call %Array* @t2_new_array()
  %v10 = add i64 0, 0
  %v11 = call %Slot @t2_aget(%Array* %a0, i64 %v10)
  call void @t2_dup(%Slot %v11)
  call void @t2_apush(%Array* %v9, %Slot %v11)
  call void @t2_dup(%Slot %v8)
  call void @t2_apush(%Array* %v9, %Slot %v8)
  call void @t2_dup(%Slot %v6)
  call void @t2_apush(%Array* %v9, %Slot %v6)
  call void @t2_dup(%Slot %v4)
  call void @t2_apush(%Array* %v9, %Slot %v4)
  %v20 = add i64 0, 0
  %v21 = call %Slot @t2_aget(%Array* %v9, i64 %v20)
  call void @t2_dup(%Slot %v21)
  store %Slot %v21, %Slot* %v0
  %v24 = add i64 0, 1
  %v25 = call %Slot @t2_aget(%Array* %v9, i64 %v24)
  %v26 = add i64 0, 2
  %v27 = call %Slot @t2_aget(%Array* %v9, i64 %v26)
  %v28 = add i64 0, 3
  %v29 = call %Slot @t2_aget(%Array* %v9, i64 %v28)
  %v30 = call %Str @t2_str(i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_Impl_INC_21, i64 0, i64 0), i64 5)
  %v31 = call i1 @t2_hexists(%Slot %v8, %Str %v30)
  br i1 %v31, label %then1, label %else2
then1:
  br label %join4
else2:
  %v32 = call %Str @t2_str(i8* getelementptr ([77 x i8], [77 x i8]* @si_Chalk_Impl_INC_22, i64 0, i64 0), i64 76)
  %v33 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_22.box to i64))
  %v34 = call %Slot @t2_concat_s(%Slot %v33, %Slot %v6)
  %v35 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_INC_23, i64 0, i64 0), i64 6)
  %v36 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_23.box to i64))
  %v37 = call %Slot @t2_concat_s(%Slot %v34, %Slot %v36)
  call void @t2_drop(%Slot %v34)
  %v39 = call %Slot @t2_concat_s(%Slot %v37, %Slot %v4)
  call void @t2_drop(%Slot %v37)
  %v41 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_INC_24, i64 0, i64 0), i64 2)
  %v42 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_24.box to i64))
  %v43 = call %Slot @t2_concat_s(%Slot %v39, %Slot %v42)
  call void @t2_drop(%Slot %v39)
  %v45 = call %Str @t2_slot_ustr_own(%Slot %v43)
  call void @t2_drop(%Slot %v43)
  %v47 = call %Str @t2_str(i8* getelementptr ([44 x i8], [44 x i8]* @si_Chalk_Impl_INC_25, i64 0, i64 0), i64 43)
  %v48 = call %Str @t2_die_msg(%Str %v45, %Str %v47)
  call void @t2_drop_str(%Str %v45)
  call void @t2_die_unwind(%Str %v48)
  %v51 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v51)
  ret %Slot %v51
dead3:
  unreachable
join4:
  %v53 = call %Slot @t2_hdelete(%Slot %v8, %Str %v30)
  %v54 = load %Slot, %Slot* %v0
  %v55 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_INC_10, i64 0, i64 0), i64 24)
  call void @t2_dup(%Slot %v53)
  call void @t2_hset(%Slot %v54, %Str %v55, %Slot %v53)
  %v58 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_INC_26, i64 0, i64 0), i64 6)
  %v59 = call i1 @t2_hexists(%Slot %v8, %Str %v58)
  br i1 %v59, label %then5, label %else6
then5:
  %v60 = call %Slot @t2_hdelete(%Slot %v8, %Str %v58)
  call void @t2_dup(%Slot %v60)
  br label %join9
else6:
  %v62 = load %Slot, %Slot* %v0
  %v63 = call %Slot @fi_Chalk_Impl_INC___DEFAULT_1(%Slot %v62)
  %v64 = load i1, i1* @t2_dying
  br i1 %v64, label %unwind7, label %cont8
unwind7:
  call void @t2_drop(%Slot %v63)
  %v66 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v66)
  ret %Slot %v66
cont8:
  br label %join9
join9:
  %v68 = phi %Slot [ %v60, %then5 ], [ %v63, %cont8 ]
  %v69 = call %Str @t2_str(i8* getelementptr ([26 x i8], [26 x i8]* @si_Chalk_Impl_INC_27, i64 0, i64 0), i64 25)
  call void @t2_hset(%Slot %v54, %Str %v69, %Slot %v68)
  %v71 = load %Slot, %Slot* %v0
  %v72 = add i1 0, 1
  %v73 = add i1 0, 0
  store i1 %v72, i1* @t2_want
  store i1 %v73, i1* @t2_void
  %v75 = call %Slot @fi_Chalk_Impl_INC___DEFAULT_2(%Slot %v71)
  %v76 = load i1, i1* @t2_dying
  br i1 %v76, label %unwind10, label %cont11
unwind10:
  call void @t2_drop(%Slot %v75)
  %v78 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v78)
  ret %Slot %v78
cont11:
  %v80 = call %Slot @t2_hnew()
  %v81 = call %Array* @t2_new_array()
  %v82 = call %Array* @t2_aderef(%Slot %v75)
  call void @t2_aappend(%Array* %v81, %Array* %v82)
  call void @t2_dup(%Slot %v80)
  call void @t2_hfroma(%Slot %v80, %Array* %v81)
  %v86 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_INC_9, i64 0, i64 0), i64 27)
  call void @t2_dup(%Slot %v80)
  call void @t2_hset(%Slot %v54, %Str %v86, %Slot %v80)
  %v89 = call %Array* @t2_new_array()
  %v90 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v89, %Array* %v90)
  %v92 = call %Slot @t2_aref(%Array* %v89)
  %v93 = call %Slot @t2_slot(i8 0, i64 0)
  %v94 = select i1 %v1, %Slot %v92, %Slot %v93
  call void @t2_dup(%Slot %v94)
  ret %Slot %v94
}

define internal %Slot @fi_Chalk_Impl_INC___INITFIELDS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_INC___INITFIELDS(%Array* %args)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_INC_enter(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = add i1 0, 1
  %v3 = call %Slot @t2_box_bool(i1 %v2)
  %v4 = call %Str @t2_slot_key(%Slot %a1)
  %v5 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_INC_9, i64 0, i64 0), i64 27)
  %v6 = call %Slot @t2_hget(%Slot %a0, %Str %v5)
  call void @t2_hset(%Slot %v6, %Str %v4, %Slot %v3)
  call void @t2_drop_str(%Str %v4)
  %v9 = call %Slot @t2_box_bool(i1 %v2)
  ret %Slot %v9
}

define internal %Slot @fi_Chalk_Impl_INC_enter_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_Impl_INC_19, i64 0, i64 0), i64 23)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @fi_Chalk_Impl_INC_enter(%Slot %a0, %Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_INC_new(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $line
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1.s = alloca %HScalar  ; my $file
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v1.s
  %v1 = getelementptr %HScalar, %HScalar* %v1.s, i32 0, i32 1, i32 0
  %v2.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v2.s
  %v2 = getelementptr %HScalar, %HScalar* %v2.s, i32 0, i32 1, i32 0
  %v3 = load i1, i1* @t2_want
  %v4 = load i1, i1* @t2_void
  %v5 = add i64 0, 0
  %v6 = call %Slot @t2_aget(%Array* %a0, i64 %v5)
  %v7 = add i64 0, 1
  %v8 = call %Array* @t2_args_from(%Array* %a0, i64 %v7)
  %v9 = call %Slot @t2_hnew()
  call void @t2_dup(%Slot %v9)
  call void @t2_hfroma(%Slot %v9, %Array* %v8)
  %v12 = call %Slot @t2_hnew()
  %v13 = call %Str @t2_str(i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_INC_20, i64 0, i64 0), i64 16)
  call void @t2_dup(%Slot %v12)
  %v15 = call %Slot @t2_bless(%Slot %v12, %Str %v13)
  call void @t2_dup(%Slot %v15)
  store %Slot %v15, %Slot* %v2
  %v18 = add i64 0, 0
  %v19 = call %Array* @t2_caller(i64 %v18)
  %v20 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v20, %Array* %v19)
  %v22 = add i64 0, 1
  %v23 = call %Slot @t2_aget(%Array* %v20, i64 %v22)
  call void @t2_dup(%Slot %v23)
  store %Slot %v23, %Slot* %v1
  %v26 = add i64 0, 2
  %v27 = call %Slot @t2_aget(%Array* %v20, i64 %v26)
  call void @t2_dup(%Slot %v27)
  store %Slot %v27, %Slot* %v0
  %v30 = call %Array* @t2_new_args()
  %v31 = call %Slot @t2_sref(%Slot* %v2)
  call void @t2_dup(%Slot %v31)
  call void @t2_apush_alias(%Array* %v30, %Slot %v31)
  call void @t2_dup(%Slot %v9)
  %v35 = call %Slot @t2_fresh(%Slot %v9)
  call void @t2_dup(%Slot %v35)
  call void @t2_apush_alias(%Array* %v30, %Slot %v35)
  %v38 = call %Slot @t2_sref(%Slot* %v1)
  call void @t2_dup(%Slot %v38)
  call void @t2_apush_alias(%Array* %v30, %Slot %v38)
  %v41 = call %Slot @t2_sref(%Slot* %v0)
  call void @t2_dup(%Slot %v41)
  call void @t2_apush_alias(%Array* %v30, %Slot %v41)
  %v44 = add i1 0, 0
  %v45 = add i1 0, 1
  store i1 %v44, i1* @t2_want
  store i1 %v45, i1* @t2_void
  %v47 = call %Slot @fi_Chalk_Impl_INC___INITFIELDS(%Array* %v30)
  call void @t2_drop(%Slot %v47)
  %v49 = load i1, i1* @t2_dying
  br i1 %v49, label %unwind1, label %cont2
unwind1:
  %v50 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v50)
  ret %Slot %v50
cont2:
  call void @t2_dup(%Slot %v9)
  %v53 = call i64 @t2_hcount(%Slot %v9)
  %v54 = call i1 @t2_truth_i64(i64 %v53)
  br i1 %v54, label %then3, label %else5
then3:
  %v55 = call %Str @t2_str(i8* getelementptr ([61 x i8], [61 x i8]* @si_Chalk_Impl_INC_28, i64 0, i64 0), i64 60)
  call void @t2_dup(%Slot %v9)
  %v57 = call %Array* @t2_hkeys(%Slot %v9)
  %v58 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_INC_29, i64 0, i64 0), i64 2)
  %v59 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_29.box to i64))
  %v60 = call %Slot @t2_join_s(%Slot %v59, %Array* %v57)
  %v61 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_28.box to i64))
  %v62 = call %Slot @t2_concat_s(%Slot %v61, %Slot %v60)
  call void @t2_drop(%Slot %v60)
  %v64 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_INC_30, i64 0, i64 0), i64 4)
  %v65 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_30.box to i64))
  %v66 = call %Slot @t2_concat_s(%Slot %v62, %Slot %v65)
  call void @t2_drop(%Slot %v62)
  %v68 = load %Slot, %Slot* %v1
  %v69 = call %Slot @t2_concat_s(%Slot %v66, %Slot %v68)
  call void @t2_drop(%Slot %v66)
  %v71 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_INC_23, i64 0, i64 0), i64 6)
  %v72 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_23.box to i64))
  %v73 = call %Slot @t2_concat_s(%Slot %v69, %Slot %v72)
  call void @t2_drop(%Slot %v69)
  %v75 = load %Slot, %Slot* %v0
  %v76 = call %Slot @t2_concat_s(%Slot %v73, %Slot %v75)
  call void @t2_drop(%Slot %v73)
  %v78 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_INC_24, i64 0, i64 0), i64 2)
  %v79 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_24.box to i64))
  %v80 = call %Slot @t2_concat_s(%Slot %v76, %Slot %v79)
  call void @t2_drop(%Slot %v76)
  %v82 = call %Str @t2_slot_ustr_own(%Slot %v80)
  call void @t2_drop(%Slot %v80)
  %v84 = call %Str @t2_str(i8* getelementptr ([35 x i8], [35 x i8]* @si_Chalk_Impl_INC_31, i64 0, i64 0), i64 34)
  %v85 = call %Str @t2_die_msg(%Str %v82, %Str %v84)
  call void @t2_drop_str(%Str %v82)
  call void @t2_die_unwind(%Str %v85)
  %v88 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v88)
  ret %Slot %v88
dead4:
  unreachable
else5:
  br label %join6
join6:
  %v90 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v90)
  ret %Slot %v90
}

define internal %Slot @fi_Chalk_Impl_INC_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_INC_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_INC_refuse(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_Impl_INC_2, i64 0, i64 0), i64 28)
  %v3 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_2.box to i64))
  %v4 = call %Slot @t2_concat_s(%Slot %v3, %Slot %a0)
  %v5 = call %Str @t2_str(i8* getelementptr ([2 x i8], [2 x i8]* @si_Chalk_Impl_INC_3, i64 0, i64 0), i64 1)
  %v6 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_3.box to i64))
  %v7 = call %Slot @t2_concat_s(%Slot %v4, %Slot %v6)
  call void @t2_drop(%Slot %v4)
  %v9 = call %Str @t2_slot_str_own(%Slot %v7)
  call void @t2_drop(%Slot %v7)
  call void @t2_eprint(%Str %v9)
  call void @t2_drop_str(%Str %v9)
  %v13 = add i64 0, 1
  %v14 = add i64 0, 255
  call void @t2_exit(i64 %v14)
  unreachable
dead1:
  unreachable
}

define internal %Slot @fi_Chalk_Impl_INC_refuse_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 0, i64 1, i64 1, i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_INC_1, i64 0, i64 0), i64 24)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @fi_Chalk_Impl_INC_refuse(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::Impl::INPUT_RECORD_SEPARATOR
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_1 = private unnamed_addr constant [43 x i8] c"Chalk::Impl::INPUT_RECORD_SEPARATOR::STORE\00"
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_2 = private unnamed_addr constant [36 x i8] c"Chalk::Impl::INPUT_RECORD_SEPARATOR\00"
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_3 = private unnamed_addr constant [80 x i8] c"Unrecognized parameters for \22Chalk::Impl::INPUT_RECORD_SEPARATOR\22 constructor: \00"
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_3.box = private constant %Str { i8* getelementptr ([80 x i8], [80 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_3, i64 0, i64 0), i64 79, i8 0 }
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_4 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_4.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_4, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_5 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_5.box = private constant %Str { i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_5, i64 0, i64 0), i64 4, i8 0 }
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_6 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_6.box = private constant %Str { i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_6, i64 0, i64 0), i64 6, i8 0 }
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_7 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_7.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_7, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_8 = private unnamed_addr constant [54 x i8] c" at Chalk::Impl::INPUT_RECORD_SEPARATOR::new line 6.\0A\00"
define internal %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR_FETCH(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Slot @t2_rs_get()
  %v3 = load i1, i1* @t2_dying
  br i1 %v3, label %unwind1, label %cont2
unwind1:
  %v4 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v4)
  ret %Slot %v4
cont2:
  call void @t2_dup(%Slot %v2)
  ret %Slot %v2
}

define internal %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR_FETCH(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR_STORE(%Slot %a0, %Slot %a1) {
entry0:
  %v0.s = alloca %HScalar  ; my $value
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  call void @t2_dup(%Slot %a1)
  store %Slot %a1, %Slot* %v0
  %v5 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v5)
  call void @t2_rs_set(%Slot %v5)
  %v7 = call %Slot @t2_slot(i8 0, i64 0)
  %v8 = load i1, i1* @t2_dying
  br i1 %v8, label %unwind1, label %cont2
unwind1:
  %v9 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v9)
  ret %Slot %v9
cont2:
  %v11 = call %Array* @t2_new_array()
  %v12 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v11, %Array* %v12)
  %v14 = call %Slot @t2_aref(%Array* %v11)
  %v15 = call %Slot @t2_slot(i8 0, i64 0)
  %v16 = select i1 %v1, %Slot %v14, %Slot %v15
  call void @t2_dup(%Slot %v16)
  ret %Slot %v16
}

define internal %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([43 x i8], [43 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_1, i64 0, i64 0), i64 42)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR_STORE(%Slot %a0, %Slot %a1)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR___INITFIELDS() {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Array* @t2_new_array()
  %v3 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v2, %Array* %v3)
  %v5 = call %Slot @t2_aref(%Array* %v2)
  %v6 = call %Slot @t2_slot(i8 0, i64 0)
  %v7 = select i1 %v0, %Slot %v5, %Slot %v6
  call void @t2_dup(%Slot %v7)
  ret %Slot %v7
}

define internal %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR___INITFIELDS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR___INITFIELDS()
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR_new(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $line
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1.s = alloca %HScalar  ; my $file
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v1.s
  %v1 = getelementptr %HScalar, %HScalar* %v1.s, i32 0, i32 1, i32 0
  %v2.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v2.s
  %v2 = getelementptr %HScalar, %HScalar* %v2.s, i32 0, i32 1, i32 0
  %v3 = load i1, i1* @t2_want
  %v4 = load i1, i1* @t2_void
  %v5 = add i64 0, 0
  %v6 = call %Slot @t2_aget(%Array* %a0, i64 %v5)
  %v7 = add i64 0, 1
  %v8 = call %Array* @t2_args_from(%Array* %a0, i64 %v7)
  %v9 = call %Slot @t2_hnew()
  call void @t2_dup(%Slot %v9)
  call void @t2_hfroma(%Slot %v9, %Array* %v8)
  %v12 = call %Slot @t2_hnew()
  %v13 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_2, i64 0, i64 0), i64 35)
  call void @t2_dup(%Slot %v12)
  %v15 = call %Slot @t2_bless(%Slot %v12, %Str %v13)
  call void @t2_dup(%Slot %v15)
  store %Slot %v15, %Slot* %v2
  %v18 = add i64 0, 0
  %v19 = call %Array* @t2_caller(i64 %v18)
  %v20 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v20, %Array* %v19)
  %v22 = add i64 0, 1
  %v23 = call %Slot @t2_aget(%Array* %v20, i64 %v22)
  call void @t2_dup(%Slot %v23)
  store %Slot %v23, %Slot* %v1
  %v26 = add i64 0, 2
  %v27 = call %Slot @t2_aget(%Array* %v20, i64 %v26)
  call void @t2_dup(%Slot %v27)
  store %Slot %v27, %Slot* %v0
  %v30 = load %Slot, %Slot* %v2
  %v31 = add i1 0, 0
  %v32 = add i1 0, 1
  store i1 %v31, i1* @t2_want
  store i1 %v32, i1* @t2_void
  %v34 = call %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR___INITFIELDS()
  call void @t2_drop(%Slot %v34)
  %v36 = load i1, i1* @t2_dying
  br i1 %v36, label %unwind1, label %cont2
unwind1:
  %v37 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v37)
  ret %Slot %v37
cont2:
  call void @t2_dup(%Slot %v9)
  %v40 = call i64 @t2_hcount(%Slot %v9)
  %v41 = call i1 @t2_truth_i64(i64 %v40)
  br i1 %v41, label %then3, label %else5
then3:
  %v42 = call %Str @t2_str(i8* getelementptr ([80 x i8], [80 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_3, i64 0, i64 0), i64 79)
  call void @t2_dup(%Slot %v9)
  %v44 = call %Array* @t2_hkeys(%Slot %v9)
  %v45 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_4, i64 0, i64 0), i64 2)
  %v46 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_4.box to i64))
  %v47 = call %Slot @t2_join_s(%Slot %v46, %Array* %v44)
  %v48 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_3.box to i64))
  %v49 = call %Slot @t2_concat_s(%Slot %v48, %Slot %v47)
  call void @t2_drop(%Slot %v47)
  %v51 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_5, i64 0, i64 0), i64 4)
  %v52 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_5.box to i64))
  %v53 = call %Slot @t2_concat_s(%Slot %v49, %Slot %v52)
  call void @t2_drop(%Slot %v49)
  %v55 = load %Slot, %Slot* %v1
  %v56 = call %Slot @t2_concat_s(%Slot %v53, %Slot %v55)
  call void @t2_drop(%Slot %v53)
  %v58 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_6, i64 0, i64 0), i64 6)
  %v59 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_6.box to i64))
  %v60 = call %Slot @t2_concat_s(%Slot %v56, %Slot %v59)
  call void @t2_drop(%Slot %v56)
  %v62 = load %Slot, %Slot* %v0
  %v63 = call %Slot @t2_concat_s(%Slot %v60, %Slot %v62)
  call void @t2_drop(%Slot %v60)
  %v65 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_7, i64 0, i64 0), i64 2)
  %v66 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_7.box to i64))
  %v67 = call %Slot @t2_concat_s(%Slot %v63, %Slot %v66)
  call void @t2_drop(%Slot %v63)
  %v69 = call %Str @t2_slot_ustr_own(%Slot %v67)
  call void @t2_drop(%Slot %v67)
  %v71 = call %Str @t2_str(i8* getelementptr ([54 x i8], [54 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_8, i64 0, i64 0), i64 53)
  %v72 = call %Str @t2_die_msg(%Str %v69, %Str %v71)
  call void @t2_drop_str(%Str %v69)
  call void @t2_die_unwind(%Str %v72)
  %v75 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v75)
  ret %Slot %v75
dead4:
  unreachable
else5:
  br label %join6
join6:
  %v77 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v77)
  ret %Slot %v77
}

define internal %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::Impl::OS_ERROR
@si_Chalk_Impl_OS_ERROR_1 = private unnamed_addr constant [29 x i8] c"Chalk::Impl::OS_ERROR::STORE\00"
@si_Chalk_Impl_OS_ERROR_2 = private unnamed_addr constant [22 x i8] c"Chalk::Impl::OS_ERROR\00"
@si_Chalk_Impl_OS_ERROR_3 = private unnamed_addr constant [66 x i8] c"Unrecognized parameters for \22Chalk::Impl::OS_ERROR\22 constructor: \00"
@si_Chalk_Impl_OS_ERROR_3.box = private constant %Str { i8* getelementptr ([66 x i8], [66 x i8]* @si_Chalk_Impl_OS_ERROR_3, i64 0, i64 0), i64 65, i8 0 }
@si_Chalk_Impl_OS_ERROR_4 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_OS_ERROR_4.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_OS_ERROR_4, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_OS_ERROR_5 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_OS_ERROR_5.box = private constant %Str { i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_OS_ERROR_5, i64 0, i64 0), i64 4, i8 0 }
@si_Chalk_Impl_OS_ERROR_6 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_OS_ERROR_6.box = private constant %Str { i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_OS_ERROR_6, i64 0, i64 0), i64 6, i8 0 }
@si_Chalk_Impl_OS_ERROR_7 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_OS_ERROR_7.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_OS_ERROR_7, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_OS_ERROR_8 = private unnamed_addr constant [40 x i8] c" at Chalk::Impl::OS_ERROR::new line 6.\0A\00"
define internal %Slot @fi_Chalk_Impl_OS_ERROR_FETCH(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Slot @t2_errno_str()
  %v3 = load i1, i1* @t2_dying
  br i1 %v3, label %unwind1, label %cont2
unwind1:
  %v4 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v4)
  ret %Slot %v4
cont2:
  call void @t2_dup(%Slot %v2)
  ret %Slot %v2
}

define internal %Slot @fi_Chalk_Impl_OS_ERROR_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @fi_Chalk_Impl_OS_ERROR_FETCH(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_OS_ERROR_STORE(%Slot %a0, %Slot %a1) {
entry0:
  %v0.s = alloca %HScalar  ; my $value
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  call void @t2_dup(%Slot %a1)
  store %Slot %a1, %Slot* %v0
  %v5 = load %Slot, %Slot* %v0
  %v6 = call i64 @t2_slot_i64(%Slot %v5)
  %v7.a0 = trunc i64 %v6 to i32
  call void @t2_set_errno(i32 %v7.a0)
  %v7 = call %Slot @t2_slot(i8 0, i64 0)
  %v8 = load i1, i1* @t2_dying
  br i1 %v8, label %unwind1, label %cont2
unwind1:
  %v9 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v9)
  ret %Slot %v9
cont2:
  %v11 = call %Array* @t2_new_array()
  %v12 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v11, %Array* %v12)
  %v14 = call %Slot @t2_aref(%Array* %v11)
  %v15 = call %Slot @t2_slot(i8 0, i64 0)
  %v16 = select i1 %v1, %Slot %v14, %Slot %v15
  call void @t2_dup(%Slot %v16)
  ret %Slot %v16
}

define internal %Slot @fi_Chalk_Impl_OS_ERROR_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_Impl_OS_ERROR_1, i64 0, i64 0), i64 28)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @fi_Chalk_Impl_OS_ERROR_STORE(%Slot %a0, %Slot %a1)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_OS_ERROR___INITFIELDS() {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Array* @t2_new_array()
  %v3 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v2, %Array* %v3)
  %v5 = call %Slot @t2_aref(%Array* %v2)
  %v6 = call %Slot @t2_slot(i8 0, i64 0)
  %v7 = select i1 %v0, %Slot %v5, %Slot %v6
  call void @t2_dup(%Slot %v7)
  ret %Slot %v7
}

define internal %Slot @fi_Chalk_Impl_OS_ERROR___INITFIELDS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_OS_ERROR___INITFIELDS()
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_OS_ERROR_new(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $line
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1.s = alloca %HScalar  ; my $file
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v1.s
  %v1 = getelementptr %HScalar, %HScalar* %v1.s, i32 0, i32 1, i32 0
  %v2.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v2.s
  %v2 = getelementptr %HScalar, %HScalar* %v2.s, i32 0, i32 1, i32 0
  %v3 = load i1, i1* @t2_want
  %v4 = load i1, i1* @t2_void
  %v5 = add i64 0, 0
  %v6 = call %Slot @t2_aget(%Array* %a0, i64 %v5)
  %v7 = add i64 0, 1
  %v8 = call %Array* @t2_args_from(%Array* %a0, i64 %v7)
  %v9 = call %Slot @t2_hnew()
  call void @t2_dup(%Slot %v9)
  call void @t2_hfroma(%Slot %v9, %Array* %v8)
  %v12 = call %Slot @t2_hnew()
  %v13 = call %Str @t2_str(i8* getelementptr ([22 x i8], [22 x i8]* @si_Chalk_Impl_OS_ERROR_2, i64 0, i64 0), i64 21)
  call void @t2_dup(%Slot %v12)
  %v15 = call %Slot @t2_bless(%Slot %v12, %Str %v13)
  call void @t2_dup(%Slot %v15)
  store %Slot %v15, %Slot* %v2
  %v18 = add i64 0, 0
  %v19 = call %Array* @t2_caller(i64 %v18)
  %v20 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v20, %Array* %v19)
  %v22 = add i64 0, 1
  %v23 = call %Slot @t2_aget(%Array* %v20, i64 %v22)
  call void @t2_dup(%Slot %v23)
  store %Slot %v23, %Slot* %v1
  %v26 = add i64 0, 2
  %v27 = call %Slot @t2_aget(%Array* %v20, i64 %v26)
  call void @t2_dup(%Slot %v27)
  store %Slot %v27, %Slot* %v0
  %v30 = load %Slot, %Slot* %v2
  %v31 = add i1 0, 0
  %v32 = add i1 0, 1
  store i1 %v31, i1* @t2_want
  store i1 %v32, i1* @t2_void
  %v34 = call %Slot @fi_Chalk_Impl_OS_ERROR___INITFIELDS()
  call void @t2_drop(%Slot %v34)
  %v36 = load i1, i1* @t2_dying
  br i1 %v36, label %unwind1, label %cont2
unwind1:
  %v37 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v37)
  ret %Slot %v37
cont2:
  call void @t2_dup(%Slot %v9)
  %v40 = call i64 @t2_hcount(%Slot %v9)
  %v41 = call i1 @t2_truth_i64(i64 %v40)
  br i1 %v41, label %then3, label %else5
then3:
  %v42 = call %Str @t2_str(i8* getelementptr ([66 x i8], [66 x i8]* @si_Chalk_Impl_OS_ERROR_3, i64 0, i64 0), i64 65)
  call void @t2_dup(%Slot %v9)
  %v44 = call %Array* @t2_hkeys(%Slot %v9)
  %v45 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_OS_ERROR_4, i64 0, i64 0), i64 2)
  %v46 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_OS_ERROR_4.box to i64))
  %v47 = call %Slot @t2_join_s(%Slot %v46, %Array* %v44)
  %v48 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_OS_ERROR_3.box to i64))
  %v49 = call %Slot @t2_concat_s(%Slot %v48, %Slot %v47)
  call void @t2_drop(%Slot %v47)
  %v51 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_OS_ERROR_5, i64 0, i64 0), i64 4)
  %v52 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_OS_ERROR_5.box to i64))
  %v53 = call %Slot @t2_concat_s(%Slot %v49, %Slot %v52)
  call void @t2_drop(%Slot %v49)
  %v55 = load %Slot, %Slot* %v1
  %v56 = call %Slot @t2_concat_s(%Slot %v53, %Slot %v55)
  call void @t2_drop(%Slot %v53)
  %v58 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_OS_ERROR_6, i64 0, i64 0), i64 6)
  %v59 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_OS_ERROR_6.box to i64))
  %v60 = call %Slot @t2_concat_s(%Slot %v56, %Slot %v59)
  call void @t2_drop(%Slot %v56)
  %v62 = load %Slot, %Slot* %v0
  %v63 = call %Slot @t2_concat_s(%Slot %v60, %Slot %v62)
  call void @t2_drop(%Slot %v60)
  %v65 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_OS_ERROR_7, i64 0, i64 0), i64 2)
  %v66 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_OS_ERROR_7.box to i64))
  %v67 = call %Slot @t2_concat_s(%Slot %v63, %Slot %v66)
  call void @t2_drop(%Slot %v63)
  %v69 = call %Str @t2_slot_ustr_own(%Slot %v67)
  call void @t2_drop(%Slot %v67)
  %v71 = call %Str @t2_str(i8* getelementptr ([40 x i8], [40 x i8]* @si_Chalk_Impl_OS_ERROR_8, i64 0, i64 0), i64 39)
  %v72 = call %Str @t2_die_msg(%Str %v69, %Str %v71)
  call void @t2_drop_str(%Str %v69)
  call void @t2_die_unwind(%Str %v72)
  %v75 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v75)
  ret %Slot %v75
dead4:
  unreachable
else5:
  br label %join6
join6:
  %v77 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v77)
  ret %Slot %v77
}

define internal %Slot @fi_Chalk_Impl_OS_ERROR_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_OS_ERROR_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::Impl::PROCESS_ID
@si_Chalk_Impl_PROCESS_ID_1 = private unnamed_addr constant [36 x i8] c"Chalk::Impl::PROCESS_ID::$is_stored\00"
@si_Chalk_Impl_PROCESS_ID_2 = private unnamed_addr constant [33 x i8] c"Chalk::Impl::PROCESS_ID::$stored\00"
@si_Chalk_Impl_PROCESS_ID_3 = private unnamed_addr constant [31 x i8] c"Chalk::Impl::PROCESS_ID::STORE\00"
@si_Chalk_Impl_PROCESS_ID_4 = private unnamed_addr constant [24 x i8] c"Chalk::Impl::PROCESS_ID\00"
@si_Chalk_Impl_PROCESS_ID_5 = private unnamed_addr constant [68 x i8] c"Unrecognized parameters for \22Chalk::Impl::PROCESS_ID\22 constructor: \00"
@si_Chalk_Impl_PROCESS_ID_5.box = private constant %Str { i8* getelementptr ([68 x i8], [68 x i8]* @si_Chalk_Impl_PROCESS_ID_5, i64 0, i64 0), i64 67, i8 0 }
@si_Chalk_Impl_PROCESS_ID_6 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_PROCESS_ID_6.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_PROCESS_ID_6, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_PROCESS_ID_7 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_PROCESS_ID_7.box = private constant %Str { i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_PROCESS_ID_7, i64 0, i64 0), i64 4, i8 0 }
@si_Chalk_Impl_PROCESS_ID_8 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_PROCESS_ID_8.box = private constant %Str { i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_PROCESS_ID_8, i64 0, i64 0), i64 6, i8 0 }
@si_Chalk_Impl_PROCESS_ID_9 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_PROCESS_ID_9.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_PROCESS_ID_9, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_PROCESS_ID_10 = private unnamed_addr constant [42 x i8] c" at Chalk::Impl::PROCESS_ID::new line 6.\0A\00"
define internal %Slot @fi_Chalk_Impl_PROCESS_ID_FETCH(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_Impl_PROCESS_ID_1, i64 0, i64 0), i64 35)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call i1 @t2_truth_slot(%Slot %v3)
  br i1 %v4, label %then1, label %else2
then1:
  %v5 = call %Str @t2_str(i8* getelementptr ([33 x i8], [33 x i8]* @si_Chalk_Impl_PROCESS_ID_2, i64 0, i64 0), i64 32)
  %v6 = call %Slot @t2_hget(%Slot %a0, %Str %v5)
  %v7 = call %Array* @t2_new_array()
  call void @t2_dup(%Slot %v6)
  call void @t2_apush(%Array* %v7, %Slot %v6)
  %v10 = call %Slot @t2_aref(%Array* %v7)
  %v11 = select i1 %v0, %Slot %v10, %Slot %v6
  call void @t2_dup(%Slot %v11)
  br label %join5
else2:
  %v13.r = call i32 @getpid()
  %v13.x = sext i32 %v13.r to i64
  %v13 = call %Slot @t2_box_i64(i64 %v13.x)
  %v14 = load i1, i1* @t2_dying
  br i1 %v14, label %unwind3, label %cont4
unwind3:
  %v15 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v15)
  ret %Slot %v15
cont4:
  call void @t2_dup(%Slot %v13)
  br label %join5
join5:
  %v18 = phi %Slot [ %v11, %then1 ], [ %v13, %cont4 ]
  ret %Slot %v18
}

define internal %Slot @fi_Chalk_Impl_PROCESS_ID_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @fi_Chalk_Impl_PROCESS_ID_FETCH(%Slot %a0)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_PROCESS_ID_STORE(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([33 x i8], [33 x i8]* @si_Chalk_Impl_PROCESS_ID_2, i64 0, i64 0), i64 32)
  call void @t2_dup(%Slot %a1)
  call void @t2_hset(%Slot %a0, %Str %v2, %Slot %a1)
  %v5 = add i1 0, 1
  %v6 = call %Slot @t2_box_bool(i1 %v5)
  %v7 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_Impl_PROCESS_ID_1, i64 0, i64 0), i64 35)
  call void @t2_hset(%Slot %a0, %Str %v7, %Slot %v6)
  %v9 = call %Array* @t2_new_array()
  %v10 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v9, %Array* %v10)
  %v12 = call %Slot @t2_aref(%Array* %v9)
  %v13 = call %Slot @t2_slot(i8 0, i64 0)
  %v14 = select i1 %v0, %Slot %v12, %Slot %v13
  call void @t2_dup(%Slot %v14)
  ret %Slot %v14
}

define internal %Slot @fi_Chalk_Impl_PROCESS_ID_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([31 x i8], [31 x i8]* @si_Chalk_Impl_PROCESS_ID_3, i64 0, i64 0), i64 30)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @fi_Chalk_Impl_PROCESS_ID_STORE(%Slot %a0, %Slot %a1)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_PROCESS_ID___DEFAULT_1(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = add i1 0, 0
  %v3 = call %Slot @t2_box_bool(i1 %v2)
  ret %Slot %v3
}

define internal %Slot @fi_Chalk_Impl_PROCESS_ID___DEFAULT_1_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @fi_Chalk_Impl_PROCESS_ID___DEFAULT_1(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_PROCESS_ID___INITFIELDS(%Slot %a0, %Slot %a1, %Slot %a2, %Slot %a3) {
entry0:
  %v0.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  %v3 = call %Array* @t2_new_array()
  call void @t2_dup(%Slot %a0)
  call void @t2_apush(%Array* %v3, %Slot %a0)
  call void @t2_dup(%Slot %a1)
  call void @t2_apush(%Array* %v3, %Slot %a1)
  call void @t2_dup(%Slot %a2)
  call void @t2_apush(%Array* %v3, %Slot %a2)
  call void @t2_dup(%Slot %a3)
  call void @t2_apush(%Array* %v3, %Slot %a3)
  %v12 = add i64 0, 0
  %v13 = call %Slot @t2_aget(%Array* %v3, i64 %v12)
  call void @t2_dup(%Slot %v13)
  store %Slot %v13, %Slot* %v0
  %v16 = add i64 0, 1
  %v17 = call %Slot @t2_aget(%Array* %v3, i64 %v16)
  %v18 = add i64 0, 2
  %v19 = call %Slot @t2_aget(%Array* %v3, i64 %v18)
  %v20 = add i64 0, 3
  %v21 = call %Slot @t2_aget(%Array* %v3, i64 %v20)
  %v22 = call %Slot @t2_slot(i8 0, i64 0)
  %v23 = call %Str @t2_str(i8* getelementptr ([33 x i8], [33 x i8]* @si_Chalk_Impl_PROCESS_ID_2, i64 0, i64 0), i64 32)
  call void @t2_hset(%Slot %v13, %Str %v23, %Slot %v22)
  %v25 = load %Slot, %Slot* %v0
  %v26 = call %Slot @fi_Chalk_Impl_PROCESS_ID___DEFAULT_1(%Slot %v25)
  %v27 = load i1, i1* @t2_dying
  br i1 %v27, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v26)
  %v29 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v29)
  ret %Slot %v29
cont2:
  %v31 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_Impl_PROCESS_ID_1, i64 0, i64 0), i64 35)
  call void @t2_hset(%Slot %v13, %Str %v31, %Slot %v26)
  %v33 = call %Array* @t2_new_array()
  %v34 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v33, %Array* %v34)
  %v36 = call %Slot @t2_aref(%Array* %v33)
  %v37 = select i1 %v1, %Slot %v36, %Slot %v22
  call void @t2_dup(%Slot %v37)
  ret %Slot %v37
}

define internal %Slot @fi_Chalk_Impl_PROCESS_ID___INITFIELDS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %a2 = call %Slot @t2_aget(%Array* %args, i64 2)
  %a3 = call %Slot @t2_aget(%Array* %args, i64 3)
  %r = call %Slot @fi_Chalk_Impl_PROCESS_ID___INITFIELDS(%Slot %a0, %Slot %a1, %Slot %a2, %Slot %a3)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_PROCESS_ID_new(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $line
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1.s = alloca %HScalar  ; my $file
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v1.s
  %v1 = getelementptr %HScalar, %HScalar* %v1.s, i32 0, i32 1, i32 0
  %v2.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v2.s
  %v2 = getelementptr %HScalar, %HScalar* %v2.s, i32 0, i32 1, i32 0
  %v3 = load i1, i1* @t2_want
  %v4 = load i1, i1* @t2_void
  %v5 = add i64 0, 0
  %v6 = call %Slot @t2_aget(%Array* %a0, i64 %v5)
  %v7 = add i64 0, 1
  %v8 = call %Array* @t2_args_from(%Array* %a0, i64 %v7)
  %v9 = call %Slot @t2_hnew()
  call void @t2_dup(%Slot %v9)
  call void @t2_hfroma(%Slot %v9, %Array* %v8)
  %v12 = call %Slot @t2_hnew()
  %v13 = call %Str @t2_str(i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_Impl_PROCESS_ID_4, i64 0, i64 0), i64 23)
  call void @t2_dup(%Slot %v12)
  %v15 = call %Slot @t2_bless(%Slot %v12, %Str %v13)
  call void @t2_dup(%Slot %v15)
  store %Slot %v15, %Slot* %v2
  %v18 = add i64 0, 0
  %v19 = call %Array* @t2_caller(i64 %v18)
  %v20 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v20, %Array* %v19)
  %v22 = add i64 0, 1
  %v23 = call %Slot @t2_aget(%Array* %v20, i64 %v22)
  call void @t2_dup(%Slot %v23)
  store %Slot %v23, %Slot* %v1
  %v26 = add i64 0, 2
  %v27 = call %Slot @t2_aget(%Array* %v20, i64 %v26)
  call void @t2_dup(%Slot %v27)
  store %Slot %v27, %Slot* %v0
  %v30 = load %Slot, %Slot* %v2
  %v31 = add i1 0, 0
  %v32 = add i1 0, 1
  store i1 %v31, i1* @t2_want
  store i1 %v32, i1* @t2_void
  %v34 = call %Slot @fi_Chalk_Impl_PROCESS_ID___INITFIELDS(%Slot %v30, %Slot %v9, %Slot %v23, %Slot %v27)
  call void @t2_drop(%Slot %v34)
  %v36 = load i1, i1* @t2_dying
  br i1 %v36, label %unwind1, label %cont2
unwind1:
  %v37 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v37)
  ret %Slot %v37
cont2:
  call void @t2_dup(%Slot %v9)
  %v40 = call i64 @t2_hcount(%Slot %v9)
  %v41 = call i1 @t2_truth_i64(i64 %v40)
  br i1 %v41, label %then3, label %else5
then3:
  %v42 = call %Str @t2_str(i8* getelementptr ([68 x i8], [68 x i8]* @si_Chalk_Impl_PROCESS_ID_5, i64 0, i64 0), i64 67)
  call void @t2_dup(%Slot %v9)
  %v44 = call %Array* @t2_hkeys(%Slot %v9)
  %v45 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_PROCESS_ID_6, i64 0, i64 0), i64 2)
  %v46 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_PROCESS_ID_6.box to i64))
  %v47 = call %Slot @t2_join_s(%Slot %v46, %Array* %v44)
  %v48 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_PROCESS_ID_5.box to i64))
  %v49 = call %Slot @t2_concat_s(%Slot %v48, %Slot %v47)
  call void @t2_drop(%Slot %v47)
  %v51 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_PROCESS_ID_7, i64 0, i64 0), i64 4)
  %v52 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_PROCESS_ID_7.box to i64))
  %v53 = call %Slot @t2_concat_s(%Slot %v49, %Slot %v52)
  call void @t2_drop(%Slot %v49)
  %v55 = load %Slot, %Slot* %v1
  %v56 = call %Slot @t2_concat_s(%Slot %v53, %Slot %v55)
  call void @t2_drop(%Slot %v53)
  %v58 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_PROCESS_ID_8, i64 0, i64 0), i64 6)
  %v59 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_PROCESS_ID_8.box to i64))
  %v60 = call %Slot @t2_concat_s(%Slot %v56, %Slot %v59)
  call void @t2_drop(%Slot %v56)
  %v62 = load %Slot, %Slot* %v0
  %v63 = call %Slot @t2_concat_s(%Slot %v60, %Slot %v62)
  call void @t2_drop(%Slot %v60)
  %v65 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_PROCESS_ID_9, i64 0, i64 0), i64 2)
  %v66 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_PROCESS_ID_9.box to i64))
  %v67 = call %Slot @t2_concat_s(%Slot %v63, %Slot %v66)
  call void @t2_drop(%Slot %v63)
  %v69 = call %Str @t2_slot_ustr_own(%Slot %v67)
  call void @t2_drop(%Slot %v67)
  %v71 = call %Str @t2_str(i8* getelementptr ([42 x i8], [42 x i8]* @si_Chalk_Impl_PROCESS_ID_10, i64 0, i64 0), i64 41)
  %v72 = call %Str @t2_die_msg(%Str %v69, %Str %v71)
  call void @t2_drop_str(%Str %v69)
  call void @t2_die_unwind(%Str %v72)
  %v75 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v75)
  ret %Slot %v75
dead4:
  unreachable
else5:
  br label %join6
join6:
  %v77 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v77)
  ret %Slot %v77
}

define internal %Slot @fi_Chalk_Impl_PROCESS_ID_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_PROCESS_ID_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::Impl::REAL_USER_ID
@si_Chalk_Impl_REAL_USER_ID_1 = private unnamed_addr constant [33 x i8] c"Chalk::Impl::REAL_USER_ID::STORE\00"
@si_Chalk_Impl_REAL_USER_ID_2 = private unnamed_addr constant [26 x i8] c"Chalk::Impl::REAL_USER_ID\00"
@si_Chalk_Impl_REAL_USER_ID_3 = private unnamed_addr constant [70 x i8] c"Unrecognized parameters for \22Chalk::Impl::REAL_USER_ID\22 constructor: \00"
@si_Chalk_Impl_REAL_USER_ID_3.box = private constant %Str { i8* getelementptr ([70 x i8], [70 x i8]* @si_Chalk_Impl_REAL_USER_ID_3, i64 0, i64 0), i64 69, i8 0 }
@si_Chalk_Impl_REAL_USER_ID_4 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_REAL_USER_ID_4.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_REAL_USER_ID_4, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_REAL_USER_ID_5 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_REAL_USER_ID_5.box = private constant %Str { i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_REAL_USER_ID_5, i64 0, i64 0), i64 4, i8 0 }
@si_Chalk_Impl_REAL_USER_ID_6 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_REAL_USER_ID_6.box = private constant %Str { i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_REAL_USER_ID_6, i64 0, i64 0), i64 6, i8 0 }
@si_Chalk_Impl_REAL_USER_ID_7 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_REAL_USER_ID_7.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_REAL_USER_ID_7, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_REAL_USER_ID_8 = private unnamed_addr constant [44 x i8] c" at Chalk::Impl::REAL_USER_ID::new line 6.\0A\00"
define internal %Slot @fi_Chalk_Impl_REAL_USER_ID_FETCH(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2.r = call i32 @getuid()
  %v2.x = zext i32 %v2.r to i64
  %v2 = call %Slot @t2_box_i64(i64 %v2.x)
  %v3 = load i1, i1* @t2_dying
  br i1 %v3, label %unwind1, label %cont2
unwind1:
  %v4 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v4)
  ret %Slot %v4
cont2:
  call void @t2_dup(%Slot %v2)
  ret %Slot %v2
}

define internal %Slot @fi_Chalk_Impl_REAL_USER_ID_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @fi_Chalk_Impl_REAL_USER_ID_FETCH(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_REAL_USER_ID_STORE(%Slot %a0, %Slot %a1) {
entry0:
  %v0.s = alloca %HScalar  ; my $value
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  call void @t2_dup(%Slot %a1)
  store %Slot %a1, %Slot* %v0
  %v5 = load %Slot, %Slot* %v0
  %v6 = call i64 @t2_slot_i64(%Slot %v5)
  %v7 = add i64 0, -1
  %v8.a0 = trunc i64 %v6 to i32
  %v8.a1 = trunc i64 %v7 to i32
  %v8.r = call i32 @setreuid(i32 %v8.a0, i32 %v8.a1)
  %v8.x = sext i32 %v8.r to i64
  %v8 = call %Slot @t2_box_i64(i64 %v8.x)
  %v9 = load i1, i1* @t2_dying
  br i1 %v9, label %unwind1, label %cont2
unwind1:
  %v10 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v10)
  ret %Slot %v10
cont2:
  %v12 = call %Array* @t2_new_array()
  %v13 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v12, %Array* %v13)
  %v15 = call %Slot @t2_aref(%Array* %v12)
  %v16 = call %Slot @t2_slot(i8 0, i64 0)
  %v17 = select i1 %v1, %Slot %v15, %Slot %v16
  call void @t2_dup(%Slot %v17)
  ret %Slot %v17
}

define internal %Slot @fi_Chalk_Impl_REAL_USER_ID_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([33 x i8], [33 x i8]* @si_Chalk_Impl_REAL_USER_ID_1, i64 0, i64 0), i64 32)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @fi_Chalk_Impl_REAL_USER_ID_STORE(%Slot %a0, %Slot %a1)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_REAL_USER_ID___INITFIELDS() {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Array* @t2_new_array()
  %v3 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v2, %Array* %v3)
  %v5 = call %Slot @t2_aref(%Array* %v2)
  %v6 = call %Slot @t2_slot(i8 0, i64 0)
  %v7 = select i1 %v0, %Slot %v5, %Slot %v6
  call void @t2_dup(%Slot %v7)
  ret %Slot %v7
}

define internal %Slot @fi_Chalk_Impl_REAL_USER_ID___INITFIELDS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_REAL_USER_ID___INITFIELDS()
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_REAL_USER_ID_new(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $line
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1.s = alloca %HScalar  ; my $file
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v1.s
  %v1 = getelementptr %HScalar, %HScalar* %v1.s, i32 0, i32 1, i32 0
  %v2.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v2.s
  %v2 = getelementptr %HScalar, %HScalar* %v2.s, i32 0, i32 1, i32 0
  %v3 = load i1, i1* @t2_want
  %v4 = load i1, i1* @t2_void
  %v5 = add i64 0, 0
  %v6 = call %Slot @t2_aget(%Array* %a0, i64 %v5)
  %v7 = add i64 0, 1
  %v8 = call %Array* @t2_args_from(%Array* %a0, i64 %v7)
  %v9 = call %Slot @t2_hnew()
  call void @t2_dup(%Slot %v9)
  call void @t2_hfroma(%Slot %v9, %Array* %v8)
  %v12 = call %Slot @t2_hnew()
  %v13 = call %Str @t2_str(i8* getelementptr ([26 x i8], [26 x i8]* @si_Chalk_Impl_REAL_USER_ID_2, i64 0, i64 0), i64 25)
  call void @t2_dup(%Slot %v12)
  %v15 = call %Slot @t2_bless(%Slot %v12, %Str %v13)
  call void @t2_dup(%Slot %v15)
  store %Slot %v15, %Slot* %v2
  %v18 = add i64 0, 0
  %v19 = call %Array* @t2_caller(i64 %v18)
  %v20 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v20, %Array* %v19)
  %v22 = add i64 0, 1
  %v23 = call %Slot @t2_aget(%Array* %v20, i64 %v22)
  call void @t2_dup(%Slot %v23)
  store %Slot %v23, %Slot* %v1
  %v26 = add i64 0, 2
  %v27 = call %Slot @t2_aget(%Array* %v20, i64 %v26)
  call void @t2_dup(%Slot %v27)
  store %Slot %v27, %Slot* %v0
  %v30 = load %Slot, %Slot* %v2
  %v31 = add i1 0, 0
  %v32 = add i1 0, 1
  store i1 %v31, i1* @t2_want
  store i1 %v32, i1* @t2_void
  %v34 = call %Slot @fi_Chalk_Impl_REAL_USER_ID___INITFIELDS()
  call void @t2_drop(%Slot %v34)
  %v36 = load i1, i1* @t2_dying
  br i1 %v36, label %unwind1, label %cont2
unwind1:
  %v37 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v37)
  ret %Slot %v37
cont2:
  call void @t2_dup(%Slot %v9)
  %v40 = call i64 @t2_hcount(%Slot %v9)
  %v41 = call i1 @t2_truth_i64(i64 %v40)
  br i1 %v41, label %then3, label %else5
then3:
  %v42 = call %Str @t2_str(i8* getelementptr ([70 x i8], [70 x i8]* @si_Chalk_Impl_REAL_USER_ID_3, i64 0, i64 0), i64 69)
  call void @t2_dup(%Slot %v9)
  %v44 = call %Array* @t2_hkeys(%Slot %v9)
  %v45 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_REAL_USER_ID_4, i64 0, i64 0), i64 2)
  %v46 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_REAL_USER_ID_4.box to i64))
  %v47 = call %Slot @t2_join_s(%Slot %v46, %Array* %v44)
  %v48 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_REAL_USER_ID_3.box to i64))
  %v49 = call %Slot @t2_concat_s(%Slot %v48, %Slot %v47)
  call void @t2_drop(%Slot %v47)
  %v51 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_REAL_USER_ID_5, i64 0, i64 0), i64 4)
  %v52 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_REAL_USER_ID_5.box to i64))
  %v53 = call %Slot @t2_concat_s(%Slot %v49, %Slot %v52)
  call void @t2_drop(%Slot %v49)
  %v55 = load %Slot, %Slot* %v1
  %v56 = call %Slot @t2_concat_s(%Slot %v53, %Slot %v55)
  call void @t2_drop(%Slot %v53)
  %v58 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_REAL_USER_ID_6, i64 0, i64 0), i64 6)
  %v59 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_REAL_USER_ID_6.box to i64))
  %v60 = call %Slot @t2_concat_s(%Slot %v56, %Slot %v59)
  call void @t2_drop(%Slot %v56)
  %v62 = load %Slot, %Slot* %v0
  %v63 = call %Slot @t2_concat_s(%Slot %v60, %Slot %v62)
  call void @t2_drop(%Slot %v60)
  %v65 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_REAL_USER_ID_7, i64 0, i64 0), i64 2)
  %v66 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_REAL_USER_ID_7.box to i64))
  %v67 = call %Slot @t2_concat_s(%Slot %v63, %Slot %v66)
  call void @t2_drop(%Slot %v63)
  %v69 = call %Str @t2_slot_ustr_own(%Slot %v67)
  call void @t2_drop(%Slot %v67)
  %v71 = call %Str @t2_str(i8* getelementptr ([44 x i8], [44 x i8]* @si_Chalk_Impl_REAL_USER_ID_8, i64 0, i64 0), i64 43)
  %v72 = call %Str @t2_die_msg(%Str %v69, %Str %v71)
  call void @t2_drop_str(%Str %v69)
  call void @t2_die_unwind(%Str %v72)
  %v75 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v75)
  ret %Slot %v75
dead4:
  unreachable
else5:
  br label %join6
join6:
  %v77 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v77)
  ret %Slot %v77
}

define internal %Slot @fi_Chalk_Impl_REAL_USER_ID_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_REAL_USER_ID_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::Impl::SIG
@si_Chalk_Impl_SIG_1 = private unnamed_addr constant [25 x i8] c"Chalk::Impl::SIG::refuse\00"
@si_Chalk_Impl_SIG_2 = private unnamed_addr constant [29 x i8] c"chalk: refused at run time: \00"
@si_Chalk_Impl_SIG_2.box = private constant %Str { i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_Impl_SIG_2, i64 0, i64 0), i64 28, i8 0 }
@si_Chalk_Impl_SIG_3 = private unnamed_addr constant [2 x i8] c"\0A\00"
@si_Chalk_Impl_SIG_3.box = private constant %Str { i8* getelementptr ([2 x i8], [2 x i8]* @si_Chalk_Impl_SIG_3, i64 0, i64 0), i64 1, i8 0 }
@si_Chalk_Impl_SIG_4 = private unnamed_addr constant [31 x i8] c"%SIG emptied or assigned whole\00"
@si_Chalk_Impl_SIG_4.box = private constant %Str { i8* getelementptr ([31 x i8], [31 x i8]* @si_Chalk_Impl_SIG_4, i64 0, i64 0), i64 30, i8 0 }
@si_Chalk_Impl_SIG_5 = private unnamed_addr constant [25 x i8] c"Chalk::Impl::SIG::DELETE\00"
@si_Chalk_Impl_SIG_6 = private unnamed_addr constant [27 x i8] c"Chalk::Impl::SIG::%handler\00"
@si_Chalk_Impl_SIG_7 = private unnamed_addr constant [25 x i8] c"Chalk::Impl::SIG::EXISTS\00"
@si_Chalk_Impl_SIG_8 = private unnamed_addr constant [9 x i8] c"__WARN__\00"
@si_Chalk_Impl_SIG_8.box = private constant %Str { i8* getelementptr ([9 x i8], [9 x i8]* @si_Chalk_Impl_SIG_8, i64 0, i64 0), i64 8, i8 0 }
@si_Chalk_Impl_SIG_9 = private unnamed_addr constant [8 x i8] c"__DIE__\00"
@si_Chalk_Impl_SIG_9.box = private constant %Str { i8* getelementptr ([8 x i8], [8 x i8]* @si_Chalk_Impl_SIG_9, i64 0, i64 0), i64 7, i8 0 }
@si_Chalk_Impl_SIG_10 = private unnamed_addr constant [25 x i8] c"an exists of the signal \00"
@si_Chalk_Impl_SIG_10.box = private constant %Str { i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_SIG_10, i64 0, i64 0), i64 24, i8 0 }
@si_Chalk_Impl_SIG_11 = private unnamed_addr constant [51 x i8] c" in %SIG (which signals there are is the system's)\00"
@si_Chalk_Impl_SIG_11.box = private constant %Str { i8* getelementptr ([51 x i8], [51 x i8]* @si_Chalk_Impl_SIG_11, i64 0, i64 0), i64 50, i8 0 }
@si_Chalk_Impl_SIG_12 = private unnamed_addr constant [24 x i8] c"Chalk::Impl::SIG::FETCH\00"
@si_Chalk_Impl_SIG_13 = private unnamed_addr constant [59 x i8] c"the keys of %SIG (which signals there are is the system's)\00"
@si_Chalk_Impl_SIG_13.box = private constant %Str { i8* getelementptr ([59 x i8], [59 x i8]* @si_Chalk_Impl_SIG_13, i64 0, i64 0), i64 58, i8 0 }
@si_Chalk_Impl_SIG_14 = private unnamed_addr constant [26 x i8] c"Chalk::Impl::SIG::NEXTKEY\00"
@si_Chalk_Impl_SIG_15 = private unnamed_addr constant [24 x i8] c"Chalk::Impl::SIG::STORE\00"
@si_Chalk_Impl_SIG_16 = private unnamed_addr constant [17 x i8] c"Chalk::Impl::SIG\00"
@si_Chalk_Impl_SIG_17 = private unnamed_addr constant [61 x i8] c"Unrecognized parameters for \22Chalk::Impl::SIG\22 constructor: \00"
@si_Chalk_Impl_SIG_17.box = private constant %Str { i8* getelementptr ([61 x i8], [61 x i8]* @si_Chalk_Impl_SIG_17, i64 0, i64 0), i64 60, i8 0 }
@si_Chalk_Impl_SIG_18 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_SIG_18.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_SIG_18, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_SIG_19 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_SIG_19.box = private constant %Str { i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_SIG_19, i64 0, i64 0), i64 4, i8 0 }
@si_Chalk_Impl_SIG_20 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_SIG_20.box = private constant %Str { i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_SIG_20, i64 0, i64 0), i64 6, i8 0 }
@si_Chalk_Impl_SIG_21 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_SIG_21.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_SIG_21, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_SIG_22 = private unnamed_addr constant [35 x i8] c" at Chalk::Impl::SIG::new line 6.\0A\00"
define internal %Slot @fi_Chalk_Impl_SIG_CLEAR(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([31 x i8], [31 x i8]* @si_Chalk_Impl_SIG_4, i64 0, i64 0), i64 30)
  %v3 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_4.box to i64))
  %v4 = call %Slot @fi_Chalk_Impl_SIG_refuse(%Slot %v3)
  %v5 = load i1, i1* @t2_dying
  br i1 %v5, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v4)
  %v7 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v7)
  ret %Slot %v7
cont2:
  ret %Slot %v4
}

define internal %Slot @fi_Chalk_Impl_SIG_CLEAR_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @fi_Chalk_Impl_SIG_CLEAR(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_SIG_DELETE(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_Impl_SIG_6, i64 0, i64 0), i64 26)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call %Str @t2_slot_key(%Slot %a1)
  %v5 = call %Slot @t2_hdelete(%Slot %v3, %Str %v4)
  call void @t2_drop_str(%Str %v4)
  call void @t2_dup(%Slot %v5)
  ret %Slot %v5
}

define internal %Slot @fi_Chalk_Impl_SIG_DELETE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_SIG_5, i64 0, i64 0), i64 24)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @fi_Chalk_Impl_SIG_DELETE(%Slot %a0, %Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_SIG_EXISTS(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_Impl_SIG_6, i64 0, i64 0), i64 26)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call %Str @t2_slot_key(%Slot %a1)
  %v5 = call i1 @t2_hexists(%Slot %v3, %Str %v4)
  call void @t2_drop_str(%Str %v4)
  br i1 %v5, label %then1, label %else2
then1:
  %v7 = add i1 0, 1
  %v8 = call %Slot @t2_box_bool(i1 %v7)
  %v9 = call %Array* @t2_new_array()
  call void @t2_dup(%Slot %v8)
  call void @t2_apush(%Array* %v9, %Slot %v8)
  %v12 = call %Slot @t2_aref(%Array* %v9)
  %v13 = select i1 %v0, %Slot %v12, %Slot %v8
  call void @t2_dup(%Slot %v13)
  call void @t2_drop(%Slot %v8)
  br label %join11
else2:
  %v16 = call %Str @t2_str(i8* getelementptr ([9 x i8], [9 x i8]* @si_Chalk_Impl_SIG_8, i64 0, i64 0), i64 8)
  %v17 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_8.box to i64))
  %v18 = call i64 @t2_strcmp_s(%Slot %a1, %Slot %v17)
  %v19 = add i64 0, 0
  %v20 = icmp eq i64 %v18, %v19
  br i1 %v20, label %then3, label %else4
then3:
  br label %join5
else4:
  %v21 = call %Str @t2_str(i8* getelementptr ([8 x i8], [8 x i8]* @si_Chalk_Impl_SIG_9, i64 0, i64 0), i64 7)
  %v22 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_9.box to i64))
  %v23 = call i64 @t2_strcmp_s(%Slot %a1, %Slot %v22)
  %v24 = add i64 0, 0
  %v25 = icmp eq i64 %v23, %v24
  br label %join5
join5:
  %v26 = phi i1 [ %v20, %then3 ], [ %v25, %else4 ]
  br i1 %v26, label %then6, label %else7
then6:
  %v27 = add i1 0, 0
  %v28 = call %Slot @t2_box_bool(i1 %v27)
  %v29 = call %Array* @t2_new_array()
  call void @t2_dup(%Slot %v28)
  call void @t2_apush(%Array* %v29, %Slot %v28)
  %v32 = call %Slot @t2_aref(%Array* %v29)
  %v33 = select i1 %v0, %Slot %v32, %Slot %v28
  call void @t2_dup(%Slot %v33)
  call void @t2_drop(%Slot %v28)
  br label %join10
else7:
  %v36 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_SIG_10, i64 0, i64 0), i64 24)
  %v37 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_10.box to i64))
  %v38 = call %Slot @t2_concat_s(%Slot %v37, %Slot %a1)
  %v39 = call %Str @t2_str(i8* getelementptr ([51 x i8], [51 x i8]* @si_Chalk_Impl_SIG_11, i64 0, i64 0), i64 50)
  %v40 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_11.box to i64))
  %v41 = call %Slot @t2_concat_s(%Slot %v38, %Slot %v40)
  call void @t2_drop(%Slot %v38)
  %v43 = call %Slot @fi_Chalk_Impl_SIG_refuse(%Slot %v41)
  call void @t2_drop(%Slot %v41)
  %v45 = load i1, i1* @t2_dying
  br i1 %v45, label %unwind8, label %cont9
unwind8:
  call void @t2_drop(%Slot %v43)
  %v47 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v47)
  ret %Slot %v47
cont9:
  %v49 = call %Array* @t2_new_array()
  call void @t2_dup(%Slot %v43)
  call void @t2_apush(%Array* %v49, %Slot %v43)
  %v52 = call %Slot @t2_aref(%Array* %v49)
  %v53 = select i1 %v0, %Slot %v52, %Slot %v43
  call void @t2_dup(%Slot %v53)
  call void @t2_drop(%Slot %v43)
  br label %join10
join10:
  %v56 = phi %Slot [ %v33, %then6 ], [ %v53, %cont9 ]
  br label %join11
join11:
  %v57 = phi %Slot [ %v13, %then1 ], [ %v56, %join10 ]
  ret %Slot %v57
}

define internal %Slot @fi_Chalk_Impl_SIG_EXISTS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_SIG_7, i64 0, i64 0), i64 24)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @fi_Chalk_Impl_SIG_EXISTS(%Slot %a0, %Slot %a1)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_SIG_FETCH(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_Impl_SIG_6, i64 0, i64 0), i64 26)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call %Str @t2_slot_key(%Slot %a1)
  %v5 = call %Slot @t2_hget(%Slot %v3, %Str %v4)
  call void @t2_drop_str(%Str %v4)
  call void @t2_dup(%Slot %v5)
  ret %Slot %v5
}

define internal %Slot @fi_Chalk_Impl_SIG_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_Impl_SIG_12, i64 0, i64 0), i64 23)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @fi_Chalk_Impl_SIG_FETCH(%Slot %a0, %Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_SIG_FIRSTKEY(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([59 x i8], [59 x i8]* @si_Chalk_Impl_SIG_13, i64 0, i64 0), i64 58)
  %v3 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_13.box to i64))
  %v4 = call %Slot @fi_Chalk_Impl_SIG_refuse(%Slot %v3)
  %v5 = load i1, i1* @t2_dying
  br i1 %v5, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v4)
  %v7 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v7)
  ret %Slot %v7
cont2:
  ret %Slot %v4
}

define internal %Slot @fi_Chalk_Impl_SIG_FIRSTKEY_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @fi_Chalk_Impl_SIG_FIRSTKEY(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_SIG_NEXTKEY(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([59 x i8], [59 x i8]* @si_Chalk_Impl_SIG_13, i64 0, i64 0), i64 58)
  %v3 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_13.box to i64))
  %v4 = call %Slot @fi_Chalk_Impl_SIG_refuse(%Slot %v3)
  %v5 = load i1, i1* @t2_dying
  br i1 %v5, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v4)
  %v7 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v7)
  ret %Slot %v7
cont2:
  ret %Slot %v4
}

define internal %Slot @fi_Chalk_Impl_SIG_NEXTKEY_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([26 x i8], [26 x i8]* @si_Chalk_Impl_SIG_14, i64 0, i64 0), i64 25)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @fi_Chalk_Impl_SIG_NEXTKEY(%Slot %a0, %Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_SIG_STORE(%Slot %a0, %Slot %a1, %Slot %a2) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_slot_key(%Slot %a1)
  %v3 = call %Str @t2_str(i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_Impl_SIG_6, i64 0, i64 0), i64 26)
  %v4 = call %Slot @t2_hget(%Slot %a0, %Str %v3)
  call void @t2_dup(%Slot %a2)
  call void @t2_hset(%Slot %v4, %Str %v2, %Slot %a2)
  call void @t2_drop_str(%Str %v2)
  %v8 = call %Array* @t2_new_array()
  %v9 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v8, %Array* %v9)
  %v11 = call %Slot @t2_aref(%Array* %v8)
  %v12 = call %Slot @t2_slot(i8 0, i64 0)
  %v13 = select i1 %v0, %Slot %v11, %Slot %v12
  call void @t2_dup(%Slot %v13)
  ret %Slot %v13
}

define internal %Slot @fi_Chalk_Impl_SIG_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 2, i64 2, i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_Impl_SIG_15, i64 0, i64 0), i64 23)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %a2 = call %Slot @t2_aget(%Array* %args, i64 2)
  %r = call %Slot @fi_Chalk_Impl_SIG_STORE(%Slot %a0, %Slot %a1, %Slot %a2)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_SIG___INITFIELDS(%Slot %a0, %Slot %a1, %Slot %a2, %Slot %a3) {
entry0:
  %v0.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  %v3 = call %Array* @t2_new_array()
  call void @t2_dup(%Slot %a0)
  call void @t2_apush(%Array* %v3, %Slot %a0)
  call void @t2_dup(%Slot %a1)
  call void @t2_apush(%Array* %v3, %Slot %a1)
  call void @t2_dup(%Slot %a2)
  call void @t2_apush(%Array* %v3, %Slot %a2)
  call void @t2_dup(%Slot %a3)
  call void @t2_apush(%Array* %v3, %Slot %a3)
  %v12 = add i64 0, 0
  %v13 = call %Slot @t2_aget(%Array* %v3, i64 %v12)
  call void @t2_dup(%Slot %v13)
  store %Slot %v13, %Slot* %v0
  %v16 = add i64 0, 1
  %v17 = call %Slot @t2_aget(%Array* %v3, i64 %v16)
  %v18 = add i64 0, 2
  %v19 = call %Slot @t2_aget(%Array* %v3, i64 %v18)
  %v20 = add i64 0, 3
  %v21 = call %Slot @t2_aget(%Array* %v3, i64 %v20)
  %v22 = call %Slot @t2_hnew()
  %v23 = call %Str @t2_str(i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_Impl_SIG_6, i64 0, i64 0), i64 26)
  call void @t2_dup(%Slot %v22)
  call void @t2_hset(%Slot %v13, %Str %v23, %Slot %v22)
  %v26 = call %Array* @t2_new_array()
  %v27 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v26, %Array* %v27)
  %v29 = call %Slot @t2_aref(%Array* %v26)
  %v30 = call %Slot @t2_slot(i8 0, i64 0)
  %v31 = select i1 %v1, %Slot %v29, %Slot %v30
  call void @t2_dup(%Slot %v31)
  ret %Slot %v31
}

define internal %Slot @fi_Chalk_Impl_SIG___INITFIELDS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %a2 = call %Slot @t2_aget(%Array* %args, i64 2)
  %a3 = call %Slot @t2_aget(%Array* %args, i64 3)
  %r = call %Slot @fi_Chalk_Impl_SIG___INITFIELDS(%Slot %a0, %Slot %a1, %Slot %a2, %Slot %a3)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_SIG_new(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $line
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1.s = alloca %HScalar  ; my $file
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v1.s
  %v1 = getelementptr %HScalar, %HScalar* %v1.s, i32 0, i32 1, i32 0
  %v2.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v2.s
  %v2 = getelementptr %HScalar, %HScalar* %v2.s, i32 0, i32 1, i32 0
  %v3 = load i1, i1* @t2_want
  %v4 = load i1, i1* @t2_void
  %v5 = add i64 0, 0
  %v6 = call %Slot @t2_aget(%Array* %a0, i64 %v5)
  %v7 = add i64 0, 1
  %v8 = call %Array* @t2_args_from(%Array* %a0, i64 %v7)
  %v9 = call %Slot @t2_hnew()
  call void @t2_dup(%Slot %v9)
  call void @t2_hfroma(%Slot %v9, %Array* %v8)
  %v12 = call %Slot @t2_hnew()
  %v13 = call %Str @t2_str(i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_SIG_16, i64 0, i64 0), i64 16)
  call void @t2_dup(%Slot %v12)
  %v15 = call %Slot @t2_bless(%Slot %v12, %Str %v13)
  call void @t2_dup(%Slot %v15)
  store %Slot %v15, %Slot* %v2
  %v18 = add i64 0, 0
  %v19 = call %Array* @t2_caller(i64 %v18)
  %v20 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v20, %Array* %v19)
  %v22 = add i64 0, 1
  %v23 = call %Slot @t2_aget(%Array* %v20, i64 %v22)
  call void @t2_dup(%Slot %v23)
  store %Slot %v23, %Slot* %v1
  %v26 = add i64 0, 2
  %v27 = call %Slot @t2_aget(%Array* %v20, i64 %v26)
  call void @t2_dup(%Slot %v27)
  store %Slot %v27, %Slot* %v0
  %v30 = load %Slot, %Slot* %v2
  %v31 = add i1 0, 0
  %v32 = add i1 0, 1
  store i1 %v31, i1* @t2_want
  store i1 %v32, i1* @t2_void
  %v34 = call %Slot @fi_Chalk_Impl_SIG___INITFIELDS(%Slot %v30, %Slot %v9, %Slot %v23, %Slot %v27)
  call void @t2_drop(%Slot %v34)
  %v36 = load i1, i1* @t2_dying
  br i1 %v36, label %unwind1, label %cont2
unwind1:
  %v37 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v37)
  ret %Slot %v37
cont2:
  call void @t2_dup(%Slot %v9)
  %v40 = call i64 @t2_hcount(%Slot %v9)
  %v41 = call i1 @t2_truth_i64(i64 %v40)
  br i1 %v41, label %then3, label %else5
then3:
  %v42 = call %Str @t2_str(i8* getelementptr ([61 x i8], [61 x i8]* @si_Chalk_Impl_SIG_17, i64 0, i64 0), i64 60)
  call void @t2_dup(%Slot %v9)
  %v44 = call %Array* @t2_hkeys(%Slot %v9)
  %v45 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_SIG_18, i64 0, i64 0), i64 2)
  %v46 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_18.box to i64))
  %v47 = call %Slot @t2_join_s(%Slot %v46, %Array* %v44)
  %v48 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_17.box to i64))
  %v49 = call %Slot @t2_concat_s(%Slot %v48, %Slot %v47)
  call void @t2_drop(%Slot %v47)
  %v51 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_SIG_19, i64 0, i64 0), i64 4)
  %v52 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_19.box to i64))
  %v53 = call %Slot @t2_concat_s(%Slot %v49, %Slot %v52)
  call void @t2_drop(%Slot %v49)
  %v55 = load %Slot, %Slot* %v1
  %v56 = call %Slot @t2_concat_s(%Slot %v53, %Slot %v55)
  call void @t2_drop(%Slot %v53)
  %v58 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_SIG_20, i64 0, i64 0), i64 6)
  %v59 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_20.box to i64))
  %v60 = call %Slot @t2_concat_s(%Slot %v56, %Slot %v59)
  call void @t2_drop(%Slot %v56)
  %v62 = load %Slot, %Slot* %v0
  %v63 = call %Slot @t2_concat_s(%Slot %v60, %Slot %v62)
  call void @t2_drop(%Slot %v60)
  %v65 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_SIG_21, i64 0, i64 0), i64 2)
  %v66 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_21.box to i64))
  %v67 = call %Slot @t2_concat_s(%Slot %v63, %Slot %v66)
  call void @t2_drop(%Slot %v63)
  %v69 = call %Str @t2_slot_ustr_own(%Slot %v67)
  call void @t2_drop(%Slot %v67)
  %v71 = call %Str @t2_str(i8* getelementptr ([35 x i8], [35 x i8]* @si_Chalk_Impl_SIG_22, i64 0, i64 0), i64 34)
  %v72 = call %Str @t2_die_msg(%Str %v69, %Str %v71)
  call void @t2_drop_str(%Str %v69)
  call void @t2_die_unwind(%Str %v72)
  %v75 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v75)
  ret %Slot %v75
dead4:
  unreachable
else5:
  br label %join6
join6:
  %v77 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v77)
  ret %Slot %v77
}

define internal %Slot @fi_Chalk_Impl_SIG_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_SIG_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_SIG_refuse(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_Impl_SIG_2, i64 0, i64 0), i64 28)
  %v3 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_2.box to i64))
  %v4 = call %Slot @t2_concat_s(%Slot %v3, %Slot %a0)
  %v5 = call %Str @t2_str(i8* getelementptr ([2 x i8], [2 x i8]* @si_Chalk_Impl_SIG_3, i64 0, i64 0), i64 1)
  %v6 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_3.box to i64))
  %v7 = call %Slot @t2_concat_s(%Slot %v4, %Slot %v6)
  call void @t2_drop(%Slot %v4)
  %v9 = call %Str @t2_slot_str_own(%Slot %v7)
  call void @t2_drop(%Slot %v7)
  call void @t2_eprint(%Str %v9)
  call void @t2_drop_str(%Str %v9)
  %v13 = add i64 0, 1
  %v14 = add i64 0, 255
  call void @t2_exit(i64 %v14)
  unreachable
dead1:
  unreachable
}

define internal %Slot @fi_Chalk_Impl_SIG_refuse_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 0, i64 1, i64 1, i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_SIG_1, i64 0, i64 0), i64 24)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @fi_Chalk_Impl_SIG_refuse(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::Impl::Scalar
@si_Chalk_Impl_Scalar_1 = private unnamed_addr constant [28 x i8] c"Chalk::Impl::Scalar::$value\00"
@si_Chalk_Impl_Scalar_2 = private unnamed_addr constant [27 x i8] c"Chalk::Impl::Scalar::STORE\00"
@si_Chalk_Impl_Scalar_3 = private unnamed_addr constant [20 x i8] c"Chalk::Impl::Scalar\00"
@si_Chalk_Impl_Scalar_4 = private unnamed_addr constant [64 x i8] c"Unrecognized parameters for \22Chalk::Impl::Scalar\22 constructor: \00"
@si_Chalk_Impl_Scalar_4.box = private constant %Str { i8* getelementptr ([64 x i8], [64 x i8]* @si_Chalk_Impl_Scalar_4, i64 0, i64 0), i64 63, i8 0 }
@si_Chalk_Impl_Scalar_5 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_Scalar_5.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_Scalar_5, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_Scalar_6 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_Scalar_6.box = private constant %Str { i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_Scalar_6, i64 0, i64 0), i64 4, i8 0 }
@si_Chalk_Impl_Scalar_7 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_Scalar_7.box = private constant %Str { i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_Scalar_7, i64 0, i64 0), i64 6, i8 0 }
@si_Chalk_Impl_Scalar_8 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_Scalar_8.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_Scalar_8, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_Scalar_9 = private unnamed_addr constant [38 x i8] c" at Chalk::Impl::Scalar::new line 6.\0A\00"
define internal %Slot @fi_Chalk_Impl_Scalar_FETCH(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_Scalar_1, i64 0, i64 0), i64 27)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  call void @t2_dup(%Slot %v3)
  ret %Slot %v3
}

define internal %Slot @fi_Chalk_Impl_Scalar_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @fi_Chalk_Impl_Scalar_FETCH(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_Scalar_STORE(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_Scalar_1, i64 0, i64 0), i64 27)
  call void @t2_dup(%Slot %a1)
  call void @t2_hset(%Slot %a0, %Str %v2, %Slot %a1)
  %v5 = call %Array* @t2_new_array()
  %v6 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v5, %Array* %v6)
  %v8 = call %Slot @t2_aref(%Array* %v5)
  %v9 = call %Slot @t2_slot(i8 0, i64 0)
  %v10 = select i1 %v0, %Slot %v8, %Slot %v9
  call void @t2_dup(%Slot %v10)
  ret %Slot %v10
}

define internal %Slot @fi_Chalk_Impl_Scalar_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_Impl_Scalar_2, i64 0, i64 0), i64 26)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @fi_Chalk_Impl_Scalar_STORE(%Slot %a0, %Slot %a1)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_Scalar___INITFIELDS(%Slot %a0, %Slot %a1, %Slot %a2, %Slot %a3) {
entry0:
  %v0.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  %v3 = call %Array* @t2_new_array()
  call void @t2_dup(%Slot %a0)
  call void @t2_apush(%Array* %v3, %Slot %a0)
  call void @t2_dup(%Slot %a1)
  call void @t2_apush(%Array* %v3, %Slot %a1)
  call void @t2_dup(%Slot %a2)
  call void @t2_apush(%Array* %v3, %Slot %a2)
  call void @t2_dup(%Slot %a3)
  call void @t2_apush(%Array* %v3, %Slot %a3)
  %v12 = add i64 0, 0
  %v13 = call %Slot @t2_aget(%Array* %v3, i64 %v12)
  call void @t2_dup(%Slot %v13)
  store %Slot %v13, %Slot* %v0
  %v16 = add i64 0, 1
  %v17 = call %Slot @t2_aget(%Array* %v3, i64 %v16)
  %v18 = add i64 0, 2
  %v19 = call %Slot @t2_aget(%Array* %v3, i64 %v18)
  %v20 = add i64 0, 3
  %v21 = call %Slot @t2_aget(%Array* %v3, i64 %v20)
  %v22 = call %Slot @t2_slot(i8 0, i64 0)
  %v23 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_Scalar_1, i64 0, i64 0), i64 27)
  call void @t2_hset(%Slot %v13, %Str %v23, %Slot %v22)
  %v25 = call %Array* @t2_new_array()
  %v26 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v25, %Array* %v26)
  %v28 = call %Slot @t2_aref(%Array* %v25)
  %v29 = select i1 %v1, %Slot %v28, %Slot %v22
  call void @t2_dup(%Slot %v29)
  ret %Slot %v29
}

define internal %Slot @fi_Chalk_Impl_Scalar___INITFIELDS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %a2 = call %Slot @t2_aget(%Array* %args, i64 2)
  %a3 = call %Slot @t2_aget(%Array* %args, i64 3)
  %r = call %Slot @fi_Chalk_Impl_Scalar___INITFIELDS(%Slot %a0, %Slot %a1, %Slot %a2, %Slot %a3)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_Scalar_new(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $line
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1.s = alloca %HScalar  ; my $file
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v1.s
  %v1 = getelementptr %HScalar, %HScalar* %v1.s, i32 0, i32 1, i32 0
  %v2.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v2.s
  %v2 = getelementptr %HScalar, %HScalar* %v2.s, i32 0, i32 1, i32 0
  %v3 = load i1, i1* @t2_want
  %v4 = load i1, i1* @t2_void
  %v5 = add i64 0, 0
  %v6 = call %Slot @t2_aget(%Array* %a0, i64 %v5)
  %v7 = add i64 0, 1
  %v8 = call %Array* @t2_args_from(%Array* %a0, i64 %v7)
  %v9 = call %Slot @t2_hnew()
  call void @t2_dup(%Slot %v9)
  call void @t2_hfroma(%Slot %v9, %Array* %v8)
  %v12 = call %Slot @t2_hnew()
  %v13 = call %Str @t2_str(i8* getelementptr ([20 x i8], [20 x i8]* @si_Chalk_Impl_Scalar_3, i64 0, i64 0), i64 19)
  call void @t2_dup(%Slot %v12)
  %v15 = call %Slot @t2_bless(%Slot %v12, %Str %v13)
  call void @t2_dup(%Slot %v15)
  store %Slot %v15, %Slot* %v2
  %v18 = add i64 0, 0
  %v19 = call %Array* @t2_caller(i64 %v18)
  %v20 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v20, %Array* %v19)
  %v22 = add i64 0, 1
  %v23 = call %Slot @t2_aget(%Array* %v20, i64 %v22)
  call void @t2_dup(%Slot %v23)
  store %Slot %v23, %Slot* %v1
  %v26 = add i64 0, 2
  %v27 = call %Slot @t2_aget(%Array* %v20, i64 %v26)
  call void @t2_dup(%Slot %v27)
  store %Slot %v27, %Slot* %v0
  %v30 = load %Slot, %Slot* %v2
  %v31 = add i1 0, 0
  %v32 = add i1 0, 1
  store i1 %v31, i1* @t2_want
  store i1 %v32, i1* @t2_void
  %v34 = call %Slot @fi_Chalk_Impl_Scalar___INITFIELDS(%Slot %v30, %Slot %v9, %Slot %v23, %Slot %v27)
  call void @t2_drop(%Slot %v34)
  %v36 = load i1, i1* @t2_dying
  br i1 %v36, label %unwind1, label %cont2
unwind1:
  %v37 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v37)
  ret %Slot %v37
cont2:
  call void @t2_dup(%Slot %v9)
  %v40 = call i64 @t2_hcount(%Slot %v9)
  %v41 = call i1 @t2_truth_i64(i64 %v40)
  br i1 %v41, label %then3, label %else5
then3:
  %v42 = call %Str @t2_str(i8* getelementptr ([64 x i8], [64 x i8]* @si_Chalk_Impl_Scalar_4, i64 0, i64 0), i64 63)
  call void @t2_dup(%Slot %v9)
  %v44 = call %Array* @t2_hkeys(%Slot %v9)
  %v45 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_Scalar_5, i64 0, i64 0), i64 2)
  %v46 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_Scalar_5.box to i64))
  %v47 = call %Slot @t2_join_s(%Slot %v46, %Array* %v44)
  %v48 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_Scalar_4.box to i64))
  %v49 = call %Slot @t2_concat_s(%Slot %v48, %Slot %v47)
  call void @t2_drop(%Slot %v47)
  %v51 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_Scalar_6, i64 0, i64 0), i64 4)
  %v52 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_Scalar_6.box to i64))
  %v53 = call %Slot @t2_concat_s(%Slot %v49, %Slot %v52)
  call void @t2_drop(%Slot %v49)
  %v55 = load %Slot, %Slot* %v1
  %v56 = call %Slot @t2_concat_s(%Slot %v53, %Slot %v55)
  call void @t2_drop(%Slot %v53)
  %v58 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_Scalar_7, i64 0, i64 0), i64 6)
  %v59 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_Scalar_7.box to i64))
  %v60 = call %Slot @t2_concat_s(%Slot %v56, %Slot %v59)
  call void @t2_drop(%Slot %v56)
  %v62 = load %Slot, %Slot* %v0
  %v63 = call %Slot @t2_concat_s(%Slot %v60, %Slot %v62)
  call void @t2_drop(%Slot %v60)
  %v65 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_Scalar_8, i64 0, i64 0), i64 2)
  %v66 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_Scalar_8.box to i64))
  %v67 = call %Slot @t2_concat_s(%Slot %v63, %Slot %v66)
  call void @t2_drop(%Slot %v63)
  %v69 = call %Str @t2_slot_ustr_own(%Slot %v67)
  call void @t2_drop(%Slot %v67)
  %v71 = call %Str @t2_str(i8* getelementptr ([38 x i8], [38 x i8]* @si_Chalk_Impl_Scalar_9, i64 0, i64 0), i64 37)
  %v72 = call %Str @t2_die_msg(%Str %v69, %Str %v71)
  call void @t2_drop_str(%Str %v69)
  call void @t2_die_unwind(%Str %v72)
  %v75 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v75)
  ret %Slot %v75
dead4:
  unreachable
else5:
  br label %join6
join6:
  %v77 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v77)
  ret %Slot %v77
}

define internal %Slot @fi_Chalk_Impl_Scalar_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_Scalar_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::MOP::Class
@si_Chalk_MOP_Class_1 = private unnamed_addr constant [27 x i8] c"Chalk::MOP::Class::_refuse\00"
@si_Chalk_MOP_Class_2 = private unnamed_addr constant [29 x i8] c"chalk: refused at run time: \00"
@si_Chalk_MOP_Class_2.box = private constant %Str { i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_MOP_Class_2, i64 0, i64 0), i64 28, i8 0 }
@si_Chalk_MOP_Class_3 = private unnamed_addr constant [2 x i8] c"\0A\00"
@si_Chalk_MOP_Class_3.box = private constant %Str { i8* getelementptr ([2 x i8], [2 x i8]* @si_Chalk_MOP_Class_3, i64 0, i64 0), i64 1, i8 0 }
@si_Chalk_MOP_Class_4 = private unnamed_addr constant [11 x i8] c"the stash \00"
@si_Chalk_MOP_Class_4.box = private constant %Str { i8* getelementptr ([11 x i8], [11 x i8]* @si_Chalk_MOP_Class_4, i64 0, i64 0), i64 10, i8 0 }
@si_Chalk_MOP_Class_5 = private unnamed_addr constant [25 x i8] c"Chalk::MOP::Class::$name\00"
@si_Chalk_MOP_Class_6 = private unnamed_addr constant [63 x i8] c":: emptied or assigned whole (a change to the MOP at run time)\00"
@si_Chalk_MOP_Class_6.box = private constant %Str { i8* getelementptr ([63 x i8], [63 x i8]* @si_Chalk_MOP_Class_6, i64 0, i64 0), i64 62, i8 0 }
@si_Chalk_MOP_Class_7 = private unnamed_addr constant [26 x i8] c"Chalk::MOP::Class::DELETE\00"
@si_Chalk_MOP_Class_8 = private unnamed_addr constant [25 x i8] c"a delete from the stash \00"
@si_Chalk_MOP_Class_8.box = private constant %Str { i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_8, i64 0, i64 0), i64 24, i8 0 }
@si_Chalk_MOP_Class_9 = private unnamed_addr constant [37 x i8] c":: (a change to the MOP at run time)\00"
@si_Chalk_MOP_Class_9.box = private constant %Str { i8* getelementptr ([37 x i8], [37 x i8]* @si_Chalk_MOP_Class_9, i64 0, i64 0), i64 36, i8 0 }
@si_Chalk_MOP_Class_10 = private unnamed_addr constant [26 x i8] c"Chalk::MOP::Class::EXISTS\00"
@si_Chalk_MOP_Class_11 = private unnamed_addr constant [30 x i8] c"Chalk::MOP::Class::has_symbol\00"
@si_Chalk_MOP_Class_12 = private unnamed_addr constant [28 x i8] c"Chalk::MOP::Class::$symbols\00"
@si_Chalk_MOP_Class_13 = private unnamed_addr constant [36 x i8] c"Chalk::MOP::Class::$symbols_unknown\00"
@si_Chalk_MOP_Class_14 = private unnamed_addr constant [9 x i8] c"whether \00"
@si_Chalk_MOP_Class_14.box = private constant %Str { i8* getelementptr ([9 x i8], [9 x i8]* @si_Chalk_MOP_Class_14, i64 0, i64 0), i64 8, i8 0 }
@si_Chalk_MOP_Class_15 = private unnamed_addr constant [10 x i8] c":: holds \00"
@si_Chalk_MOP_Class_15.box = private constant %Str { i8* getelementptr ([10 x i8], [10 x i8]* @si_Chalk_MOP_Class_15, i64 0, i64 0), i64 9, i8 0 }
@si_Chalk_MOP_Class_16 = private unnamed_addr constant [82 x i8] c" (its presence is not known: the toolchain made it, or no symbol table was given)\00"
@si_Chalk_MOP_Class_16.box = private constant %Str { i8* getelementptr ([82 x i8], [82 x i8]* @si_Chalk_MOP_Class_16, i64 0, i64 0), i64 81, i8 0 }
@si_Chalk_MOP_Class_17 = private unnamed_addr constant [25 x i8] c"Chalk::MOP::Class::FETCH\00"
@si_Chalk_MOP_Class_18 = private unnamed_addr constant [23 x i8] c"the keys of the stash \00"
@si_Chalk_MOP_Class_18.box = private constant %Str { i8* getelementptr ([23 x i8], [23 x i8]* @si_Chalk_MOP_Class_18, i64 0, i64 0), i64 22, i8 0 }
@si_Chalk_MOP_Class_19 = private unnamed_addr constant [46 x i8] c":: (perl's own names in it are not all known)\00"
@si_Chalk_MOP_Class_19.box = private constant %Str { i8* getelementptr ([46 x i8], [46 x i8]* @si_Chalk_MOP_Class_19, i64 0, i64 0), i64 45, i8 0 }
@si_Chalk_MOP_Class_20 = private unnamed_addr constant [27 x i8] c"Chalk::MOP::Class::NEXTKEY\00"
@si_Chalk_MOP_Class_21 = private unnamed_addr constant [25 x i8] c"Chalk::MOP::Class::STORE\00"
@si_Chalk_MOP_Class_22 = private unnamed_addr constant [24 x i8] c"a store into the stash \00"
@si_Chalk_MOP_Class_22.box = private constant %Str { i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_MOP_Class_22, i64 0, i64 0), i64 23, i8 0 }
@si_Chalk_MOP_Class_23 = private unnamed_addr constant [35 x i8] c"Chalk::MOP::Class::declare_symbols\00"
@si_Chalk_MOP_Class_24 = private unnamed_addr constant [36 x i8] c"Chalk::MOP::Class::_assert_unsealed\00"
@si_Chalk_MOP_Class_25 = private unnamed_addr constant [27 x i8] c"Chalk::MOP::Class::$sealed\00"
@si_Chalk_MOP_Class_26 = private unnamed_addr constant [20 x i8] c"Chalk::MOP::Class: \00"
@si_Chalk_MOP_Class_26.box = private constant %Str { i8* getelementptr ([20 x i8], [20 x i8]* @si_Chalk_MOP_Class_26, i64 0, i64 0), i64 19, i8 0 }
@si_Chalk_MOP_Class_27 = private unnamed_addr constant [19 x i8] c" on sealed class '\00"
@si_Chalk_MOP_Class_27.box = private constant %Str { i8* getelementptr ([19 x i8], [19 x i8]* @si_Chalk_MOP_Class_27, i64 0, i64 0), i64 18, i8 0 }
@si_Chalk_MOP_Class_28 = private unnamed_addr constant [6 x i8] c"' -- \00"
@si_Chalk_MOP_Class_28.box = private constant %Str { i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_MOP_Class_28, i64 0, i64 0), i64 5, i8 0 }
@si_Chalk_MOP_Class_29 = private unnamed_addr constant [29 x i8] c"construction ended at seal()\00"
@si_Chalk_MOP_Class_29.box = private constant %Str { i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_MOP_Class_29, i64 0, i64 0), i64 28, i8 0 }
@si_Chalk_MOP_Class_30 = private unnamed_addr constant [37 x i8] c" at lib/Chalk/MOP/Class.pm line 42.\0A\00"
@si_Chalk_MOP_Class_31 = private unnamed_addr constant [16 x i8] c"declare_symbols\00"
@si_Chalk_MOP_Class_31.box = private constant %Str { i8* getelementptr ([16 x i8], [16 x i8]* @si_Chalk_MOP_Class_31, i64 0, i64 0), i64 15, i8 0 }
@si_Chalk_MOP_Class_32 = private unnamed_addr constant [18 x i8] c"Chalk::MOP::Class\00"
@si_Chalk_MOP_Class_33 = private unnamed_addr constant [5 x i8] c"name\00"
@si_Chalk_MOP_Class_34 = private unnamed_addr constant [77 x i8] c"Required parameter 'name' is missing for \22Chalk::MOP::Class\22 constructor at \00"
@si_Chalk_MOP_Class_34.box = private constant %Str { i8* getelementptr ([77 x i8], [77 x i8]* @si_Chalk_MOP_Class_34, i64 0, i64 0), i64 76, i8 0 }
@si_Chalk_MOP_Class_35 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_MOP_Class_35.box = private constant %Str { i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_MOP_Class_35, i64 0, i64 0), i64 6, i8 0 }
@si_Chalk_MOP_Class_36 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_MOP_Class_36.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_MOP_Class_36, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_MOP_Class_37 = private unnamed_addr constant [45 x i8] c" at Chalk::MOP::Class::__INITFIELDS line 3.\0A\00"
@si_Chalk_MOP_Class_38 = private unnamed_addr constant [11 x i8] c"superclass\00"
@si_Chalk_MOP_Class_39 = private unnamed_addr constant [31 x i8] c"Chalk::MOP::Class::$superclass\00"
@si_Chalk_MOP_Class_40 = private unnamed_addr constant [12 x i8] c"parent_name\00"
@si_Chalk_MOP_Class_41 = private unnamed_addr constant [32 x i8] c"Chalk::MOP::Class::$parent_name\00"
@si_Chalk_MOP_Class_42 = private unnamed_addr constant [4 x i8] c"mop\00"
@si_Chalk_MOP_Class_43 = private unnamed_addr constant [76 x i8] c"Required parameter 'mop' is missing for \22Chalk::MOP::Class\22 constructor at \00"
@si_Chalk_MOP_Class_43.box = private constant %Str { i8* getelementptr ([76 x i8], [76 x i8]* @si_Chalk_MOP_Class_43, i64 0, i64 0), i64 75, i8 0 }
@si_Chalk_MOP_Class_44 = private unnamed_addr constant [45 x i8] c" at Chalk::MOP::Class::__INITFIELDS line 7.\0A\00"
@si_Chalk_MOP_Class_45 = private unnamed_addr constant [24 x i8] c"Chalk::MOP::Class::$mop\00"
@si_Chalk_MOP_Class_46 = private unnamed_addr constant [9 x i8] c"is_class\00"
@si_Chalk_MOP_Class_47 = private unnamed_addr constant [29 x i8] c"Chalk::MOP::Class::$is_class\00"
@si_Chalk_MOP_Class_48 = private unnamed_addr constant [27 x i8] c"Chalk::MOP::Class::@fields\00"
@si_Chalk_MOP_Class_49 = private unnamed_addr constant [28 x i8] c"Chalk::MOP::Class::@methods\00"
@si_Chalk_MOP_Class_50 = private unnamed_addr constant [25 x i8] c"Chalk::MOP::Class::@subs\00"
@si_Chalk_MOP_Class_51 = private unnamed_addr constant [28 x i8] c"Chalk::MOP::Class::@imports\00"
@si_Chalk_MOP_Class_52 = private unnamed_addr constant [34 x i8] c"Chalk::MOP::Class::@adjust_blocks\00"
@si_Chalk_MOP_Class_53 = private unnamed_addr constant [37 x i8] c"Chalk::MOP::Class::@class_scope_vars\00"
@si_Chalk_MOP_Class_54 = private unnamed_addr constant [31 x i8] c"Chalk::MOP::Class::@statements\00"
@si_Chalk_MOP_Class_55 = private unnamed_addr constant [34 x i8] c"Chalk::MOP::Class::@use_constants\00"
@si_Chalk_MOP_Class_56 = private unnamed_addr constant [29 x i8] c"Chalk::MOP::Class::@unloaded\00"
@si_Chalk_MOP_Class_57 = private unnamed_addr constant [30 x i8] c"Chalk::MOP::Class::%overloads\00"
@si_Chalk_MOP_Class_58 = private unnamed_addr constant [38 x i8] c"Chalk::MOP::Class::$overload_fallback\00"
@si_Chalk_MOP_Class_59 = private unnamed_addr constant [32 x i8] c"Chalk::MOP::Class::$constructor\00"
@si_Chalk_MOP_Class_60 = private unnamed_addr constant [32 x i8] c"Chalk::MOP::Class::$field_setup\00"
@si_Chalk_MOP_Class_61 = private unnamed_addr constant [62 x i8] c"Unrecognized parameters for \22Chalk::MOP::Class\22 constructor: \00"
@si_Chalk_MOP_Class_61.box = private constant %Str { i8* getelementptr ([62 x i8], [62 x i8]* @si_Chalk_MOP_Class_61, i64 0, i64 0), i64 61, i8 0 }
@si_Chalk_MOP_Class_62 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_MOP_Class_62.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_MOP_Class_62, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_MOP_Class_63 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_MOP_Class_63.box = private constant %Str { i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_MOP_Class_63, i64 0, i64 0), i64 4, i8 0 }
@si_Chalk_MOP_Class_64 = private unnamed_addr constant [36 x i8] c" at Chalk::MOP::Class::new line 6.\0A\00"
define internal %Slot @fi_Chalk_MOP_Class_CLEAR(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([11 x i8], [11 x i8]* @si_Chalk_MOP_Class_4, i64 0, i64 0), i64 10)
  %v3 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_5, i64 0, i64 0), i64 24)
  %v4 = call %Slot @t2_hget(%Slot %a0, %Str %v3)
  %v5 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_4.box to i64))
  %v6 = call %Slot @t2_concat_s(%Slot %v5, %Slot %v4)
  %v7 = call %Str @t2_str(i8* getelementptr ([63 x i8], [63 x i8]* @si_Chalk_MOP_Class_6, i64 0, i64 0), i64 62)
  %v8 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_6.box to i64))
  %v9 = call %Slot @t2_concat_s(%Slot %v6, %Slot %v8)
  call void @t2_drop(%Slot %v6)
  %v11 = call %Slot @fi_Chalk_MOP_Class__refuse(%Slot %v9)
  call void @t2_drop(%Slot %v9)
  %v13 = load i1, i1* @t2_dying
  br i1 %v13, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v11)
  %v15 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v15)
  ret %Slot %v15
cont2:
  ret %Slot %v11
}

define internal %Slot @fi_Chalk_MOP_Class_CLEAR_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @fi_Chalk_MOP_Class_CLEAR(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class_DELETE(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_8, i64 0, i64 0), i64 24)
  %v3 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_5, i64 0, i64 0), i64 24)
  %v4 = call %Slot @t2_hget(%Slot %a0, %Str %v3)
  %v5 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_8.box to i64))
  %v6 = call %Slot @t2_concat_s(%Slot %v5, %Slot %v4)
  %v7 = call %Str @t2_str(i8* getelementptr ([37 x i8], [37 x i8]* @si_Chalk_MOP_Class_9, i64 0, i64 0), i64 36)
  %v8 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_9.box to i64))
  %v9 = call %Slot @t2_concat_s(%Slot %v6, %Slot %v8)
  call void @t2_drop(%Slot %v6)
  %v11 = call %Slot @fi_Chalk_MOP_Class__refuse(%Slot %v9)
  call void @t2_drop(%Slot %v9)
  %v13 = load i1, i1* @t2_dying
  br i1 %v13, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v11)
  %v15 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v15)
  ret %Slot %v15
cont2:
  ret %Slot %v11
}

define internal %Slot @fi_Chalk_MOP_Class_DELETE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([26 x i8], [26 x i8]* @si_Chalk_MOP_Class_7, i64 0, i64 0), i64 25)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @fi_Chalk_MOP_Class_DELETE(%Slot %a0, %Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class_EXISTS(%Slot %a0, %Slot %a1) {
entry0:
  %v0.s = alloca %HScalar  ; my $key
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  call void @t2_dup(%Slot %a1)
  store %Slot %a1, %Slot* %v0
  %v5 = load %Slot, %Slot* %v0
  %v6 = call %Slot @fi_Chalk_MOP_Class_has_symbol(%Slot %a0, %Slot %v5)
  %v7 = load i1, i1* @t2_dying
  br i1 %v7, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v6)
  %v9 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v9)
  ret %Slot %v9
cont2:
  %v11 = call i1 @t2_defined(%Slot %v6)
  br i1 %v11, label %then3, label %else4
then3:
  %v12 = call %Array* @t2_new_array()
  call void @t2_dup(%Slot %v6)
  call void @t2_apush(%Array* %v12, %Slot %v6)
  %v15 = call %Slot @t2_aref(%Array* %v12)
  %v16 = select i1 %v1, %Slot %v15, %Slot %v6
  call void @t2_dup(%Slot %v16)
  call void @t2_drop(%Slot %v6)
  br label %join7
else4:
  call void @t2_drop(%Slot %v6)
  %v20 = call %Str @t2_str(i8* getelementptr ([9 x i8], [9 x i8]* @si_Chalk_MOP_Class_14, i64 0, i64 0), i64 8)
  %v21 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_5, i64 0, i64 0), i64 24)
  %v22 = call %Slot @t2_hget(%Slot %a0, %Str %v21)
  %v23 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_14.box to i64))
  %v24 = call %Slot @t2_concat_s(%Slot %v23, %Slot %v22)
  %v25 = call %Str @t2_str(i8* getelementptr ([10 x i8], [10 x i8]* @si_Chalk_MOP_Class_15, i64 0, i64 0), i64 9)
  %v26 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_15.box to i64))
  %v27 = call %Slot @t2_concat_s(%Slot %v24, %Slot %v26)
  call void @t2_drop(%Slot %v24)
  %v29 = load %Slot, %Slot* %v0
  %v30 = call %Slot @t2_concat_s(%Slot %v27, %Slot %v29)
  call void @t2_drop(%Slot %v27)
  %v32 = call %Str @t2_str(i8* getelementptr ([82 x i8], [82 x i8]* @si_Chalk_MOP_Class_16, i64 0, i64 0), i64 81)
  %v33 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_16.box to i64))
  %v34 = call %Slot @t2_concat_s(%Slot %v30, %Slot %v33)
  call void @t2_drop(%Slot %v30)
  %v36 = call %Slot @fi_Chalk_MOP_Class__refuse(%Slot %v34)
  call void @t2_drop(%Slot %v34)
  %v38 = load i1, i1* @t2_dying
  br i1 %v38, label %unwind5, label %cont6
unwind5:
  call void @t2_drop(%Slot %v36)
  %v40 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v40)
  ret %Slot %v40
cont6:
  %v42 = call %Array* @t2_new_array()
  call void @t2_dup(%Slot %v36)
  call void @t2_apush(%Array* %v42, %Slot %v36)
  %v45 = call %Slot @t2_aref(%Array* %v42)
  %v46 = select i1 %v1, %Slot %v45, %Slot %v36
  call void @t2_dup(%Slot %v46)
  call void @t2_drop(%Slot %v36)
  br label %join7
join7:
  %v49 = phi %Slot [ %v16, %then3 ], [ %v46, %cont6 ]
  ret %Slot %v49
}

define internal %Slot @fi_Chalk_MOP_Class_EXISTS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([26 x i8], [26 x i8]* @si_Chalk_MOP_Class_10, i64 0, i64 0), i64 25)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @fi_Chalk_MOP_Class_EXISTS(%Slot %a0, %Slot %a1)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_MOP_Class_FETCH(%Slot %a0, %Slot %a1) {
entry0:
  %v0.s = alloca %HScalar  ; my $key
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  call void @t2_dup(%Slot %a1)
  store %Slot %a1, %Slot* %v0
  %v5 = load %Slot, %Slot* %v0
  %v6 = call %Slot @fi_Chalk_MOP_Class_has_symbol(%Slot %a0, %Slot %v5)
  %v7 = load i1, i1* @t2_dying
  br i1 %v7, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v6)
  %v9 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v9)
  ret %Slot %v9
cont2:
  %v11 = call i1 @t2_defined(%Slot %v6)
  br i1 %v11, label %then3, label %else7
then3:
  %v12 = call i1 @t2_truth_slot(%Slot %v6)
  call void @t2_drop(%Slot %v6)
  br i1 %v12, label %then4, label %else5
then4:
  %v14 = add i64 0, 1
  %v15 = call %Slot @t2_box_i64(i64 %v14)
  br label %join6
else5:
  %v16 = call %Slot @t2_slot(i8 0, i64 0)
  br label %join6
join6:
  %v17 = phi %Slot [ %v15, %then4 ], [ %v16, %else5 ]
  %v18 = call %Array* @t2_new_array()
  call void @t2_dup(%Slot %v17)
  call void @t2_apush(%Array* %v18, %Slot %v17)
  %v21 = call %Slot @t2_aref(%Array* %v18)
  %v22 = select i1 %v1, %Slot %v21, %Slot %v17
  call void @t2_dup(%Slot %v22)
  br label %join10
else7:
  call void @t2_drop(%Slot %v6)
  %v25 = call %Str @t2_str(i8* getelementptr ([9 x i8], [9 x i8]* @si_Chalk_MOP_Class_14, i64 0, i64 0), i64 8)
  %v26 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_5, i64 0, i64 0), i64 24)
  %v27 = call %Slot @t2_hget(%Slot %a0, %Str %v26)
  %v28 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_14.box to i64))
  %v29 = call %Slot @t2_concat_s(%Slot %v28, %Slot %v27)
  %v30 = call %Str @t2_str(i8* getelementptr ([10 x i8], [10 x i8]* @si_Chalk_MOP_Class_15, i64 0, i64 0), i64 9)
  %v31 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_15.box to i64))
  %v32 = call %Slot @t2_concat_s(%Slot %v29, %Slot %v31)
  call void @t2_drop(%Slot %v29)
  %v34 = load %Slot, %Slot* %v0
  %v35 = call %Slot @t2_concat_s(%Slot %v32, %Slot %v34)
  call void @t2_drop(%Slot %v32)
  %v37 = call %Str @t2_str(i8* getelementptr ([82 x i8], [82 x i8]* @si_Chalk_MOP_Class_16, i64 0, i64 0), i64 81)
  %v38 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_16.box to i64))
  %v39 = call %Slot @t2_concat_s(%Slot %v35, %Slot %v38)
  call void @t2_drop(%Slot %v35)
  %v41 = call %Slot @fi_Chalk_MOP_Class__refuse(%Slot %v39)
  call void @t2_drop(%Slot %v39)
  %v43 = load i1, i1* @t2_dying
  br i1 %v43, label %unwind8, label %cont9
unwind8:
  call void @t2_drop(%Slot %v41)
  %v45 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v45)
  ret %Slot %v45
cont9:
  %v47 = call %Array* @t2_new_array()
  call void @t2_dup(%Slot %v41)
  call void @t2_apush(%Array* %v47, %Slot %v41)
  %v50 = call %Slot @t2_aref(%Array* %v47)
  %v51 = select i1 %v1, %Slot %v50, %Slot %v41
  call void @t2_dup(%Slot %v51)
  call void @t2_drop(%Slot %v41)
  br label %join10
join10:
  %v54 = phi %Slot [ %v22, %join6 ], [ %v51, %cont9 ]
  ret %Slot %v54
}

define internal %Slot @fi_Chalk_MOP_Class_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_17, i64 0, i64 0), i64 24)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @fi_Chalk_MOP_Class_FETCH(%Slot %a0, %Slot %a1)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_MOP_Class_FIRSTKEY(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([23 x i8], [23 x i8]* @si_Chalk_MOP_Class_18, i64 0, i64 0), i64 22)
  %v3 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_5, i64 0, i64 0), i64 24)
  %v4 = call %Slot @t2_hget(%Slot %a0, %Str %v3)
  %v5 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_18.box to i64))
  %v6 = call %Slot @t2_concat_s(%Slot %v5, %Slot %v4)
  %v7 = call %Str @t2_str(i8* getelementptr ([46 x i8], [46 x i8]* @si_Chalk_MOP_Class_19, i64 0, i64 0), i64 45)
  %v8 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_19.box to i64))
  %v9 = call %Slot @t2_concat_s(%Slot %v6, %Slot %v8)
  call void @t2_drop(%Slot %v6)
  %v11 = call %Slot @fi_Chalk_MOP_Class__refuse(%Slot %v9)
  call void @t2_drop(%Slot %v9)
  %v13 = load i1, i1* @t2_dying
  br i1 %v13, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v11)
  %v15 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v15)
  ret %Slot %v15
cont2:
  ret %Slot %v11
}

define internal %Slot @fi_Chalk_MOP_Class_FIRSTKEY_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @fi_Chalk_MOP_Class_FIRSTKEY(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class_NEXTKEY(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([23 x i8], [23 x i8]* @si_Chalk_MOP_Class_18, i64 0, i64 0), i64 22)
  %v3 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_5, i64 0, i64 0), i64 24)
  %v4 = call %Slot @t2_hget(%Slot %a0, %Str %v3)
  %v5 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_18.box to i64))
  %v6 = call %Slot @t2_concat_s(%Slot %v5, %Slot %v4)
  %v7 = call %Str @t2_str(i8* getelementptr ([46 x i8], [46 x i8]* @si_Chalk_MOP_Class_19, i64 0, i64 0), i64 45)
  %v8 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_19.box to i64))
  %v9 = call %Slot @t2_concat_s(%Slot %v6, %Slot %v8)
  call void @t2_drop(%Slot %v6)
  %v11 = call %Slot @fi_Chalk_MOP_Class__refuse(%Slot %v9)
  call void @t2_drop(%Slot %v9)
  %v13 = load i1, i1* @t2_dying
  br i1 %v13, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v11)
  %v15 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v15)
  ret %Slot %v15
cont2:
  ret %Slot %v11
}

define internal %Slot @fi_Chalk_MOP_Class_NEXTKEY_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_MOP_Class_20, i64 0, i64 0), i64 26)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @fi_Chalk_MOP_Class_NEXTKEY(%Slot %a0, %Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class_STORE(%Slot %a0, %Slot %a1, %Slot %a2) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_MOP_Class_22, i64 0, i64 0), i64 23)
  %v3 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_5, i64 0, i64 0), i64 24)
  %v4 = call %Slot @t2_hget(%Slot %a0, %Str %v3)
  %v5 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_22.box to i64))
  %v6 = call %Slot @t2_concat_s(%Slot %v5, %Slot %v4)
  %v7 = call %Str @t2_str(i8* getelementptr ([37 x i8], [37 x i8]* @si_Chalk_MOP_Class_9, i64 0, i64 0), i64 36)
  %v8 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_9.box to i64))
  %v9 = call %Slot @t2_concat_s(%Slot %v6, %Slot %v8)
  call void @t2_drop(%Slot %v6)
  %v11 = call %Slot @fi_Chalk_MOP_Class__refuse(%Slot %v9)
  call void @t2_drop(%Slot %v9)
  %v13 = load i1, i1* @t2_dying
  br i1 %v13, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v11)
  %v15 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v15)
  ret %Slot %v15
cont2:
  ret %Slot %v11
}

define internal %Slot @fi_Chalk_MOP_Class_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 2, i64 2, i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_21, i64 0, i64 0), i64 24)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %a2 = call %Slot @t2_aget(%Array* %args, i64 2)
  %r = call %Slot @fi_Chalk_MOP_Class_STORE(%Slot %a0, %Slot %a1, %Slot %a2)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_1(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v2)
  ret %Slot %v2
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_1_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @fi_Chalk_MOP_Class___DEFAULT_1(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_13(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = add i1 0, 0
  %v3 = call %Slot @t2_box_bool(i1 %v2)
  ret %Slot %v3
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_13_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @fi_Chalk_MOP_Class___DEFAULT_13(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_16(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = add i1 0, 0
  %v3 = call %Slot @t2_box_bool(i1 %v2)
  ret %Slot %v3
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_16_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @fi_Chalk_MOP_Class___DEFAULT_16(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_17(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v2)
  ret %Slot %v2
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_17_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @fi_Chalk_MOP_Class___DEFAULT_17(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_18(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v2)
  ret %Slot %v2
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_18_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @fi_Chalk_MOP_Class___DEFAULT_18(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_2(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v2)
  ret %Slot %v2
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_2_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @fi_Chalk_MOP_Class___DEFAULT_2(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_20(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Slot @t2_hnew()
  call void @t2_dup(%Slot %v2)
  ret %Slot %v2
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_20_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @fi_Chalk_MOP_Class___DEFAULT_20(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_4(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = add i1 0, 0
  %v3 = call %Slot @t2_box_bool(i1 %v2)
  ret %Slot %v3
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_4_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @fi_Chalk_MOP_Class___DEFAULT_4(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class___INITFIELDS(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  %v3 = add i64 0, 3
  %v4 = call %Slot @t2_aget(%Array* %a0, i64 %v3)
  %v5 = add i64 0, 2
  %v6 = call %Slot @t2_aget(%Array* %a0, i64 %v5)
  %v7 = add i64 0, 1
  %v8 = call %Slot @t2_aget(%Array* %a0, i64 %v7)
  %v9 = call %Array* @t2_new_array()
  %v10 = add i64 0, 0
  %v11 = call %Slot @t2_aget(%Array* %a0, i64 %v10)
  call void @t2_dup(%Slot %v11)
  call void @t2_apush(%Array* %v9, %Slot %v11)
  call void @t2_dup(%Slot %v8)
  call void @t2_apush(%Array* %v9, %Slot %v8)
  call void @t2_dup(%Slot %v6)
  call void @t2_apush(%Array* %v9, %Slot %v6)
  call void @t2_dup(%Slot %v4)
  call void @t2_apush(%Array* %v9, %Slot %v4)
  %v20 = add i64 0, 0
  %v21 = call %Slot @t2_aget(%Array* %v9, i64 %v20)
  call void @t2_dup(%Slot %v21)
  store %Slot %v21, %Slot* %v0
  %v24 = add i64 0, 1
  %v25 = call %Slot @t2_aget(%Array* %v9, i64 %v24)
  %v26 = add i64 0, 2
  %v27 = call %Slot @t2_aget(%Array* %v9, i64 %v26)
  %v28 = add i64 0, 3
  %v29 = call %Slot @t2_aget(%Array* %v9, i64 %v28)
  %v30 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_MOP_Class_33, i64 0, i64 0), i64 4)
  %v31 = call i1 @t2_hexists(%Slot %v8, %Str %v30)
  br i1 %v31, label %then1, label %else2
then1:
  br label %join4
else2:
  %v32 = call %Str @t2_str(i8* getelementptr ([77 x i8], [77 x i8]* @si_Chalk_MOP_Class_34, i64 0, i64 0), i64 76)
  %v33 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_34.box to i64))
  %v34 = call %Slot @t2_concat_s(%Slot %v33, %Slot %v6)
  %v35 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_MOP_Class_35, i64 0, i64 0), i64 6)
  %v36 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_35.box to i64))
  %v37 = call %Slot @t2_concat_s(%Slot %v34, %Slot %v36)
  call void @t2_drop(%Slot %v34)
  %v39 = call %Slot @t2_concat_s(%Slot %v37, %Slot %v4)
  call void @t2_drop(%Slot %v37)
  %v41 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_MOP_Class_36, i64 0, i64 0), i64 2)
  %v42 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_36.box to i64))
  %v43 = call %Slot @t2_concat_s(%Slot %v39, %Slot %v42)
  call void @t2_drop(%Slot %v39)
  %v45 = call %Str @t2_slot_ustr_own(%Slot %v43)
  call void @t2_drop(%Slot %v43)
  %v47 = call %Str @t2_str(i8* getelementptr ([45 x i8], [45 x i8]* @si_Chalk_MOP_Class_37, i64 0, i64 0), i64 44)
  %v48 = call %Str @t2_die_msg(%Str %v45, %Str %v47)
  call void @t2_drop_str(%Str %v45)
  call void @t2_die_unwind(%Str %v48)
  %v51 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v51)
  ret %Slot %v51
dead3:
  unreachable
join4:
  %v53 = call %Slot @t2_hdelete(%Slot %v8, %Str %v30)
  %v54 = load %Slot, %Slot* %v0
  %v55 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_5, i64 0, i64 0), i64 24)
  call void @t2_dup(%Slot %v53)
  call void @t2_hset(%Slot %v54, %Str %v55, %Slot %v53)
  %v58 = call %Str @t2_str(i8* getelementptr ([11 x i8], [11 x i8]* @si_Chalk_MOP_Class_38, i64 0, i64 0), i64 10)
  %v59 = call i1 @t2_hexists(%Slot %v8, %Str %v58)
  br i1 %v59, label %then5, label %else6
then5:
  %v60 = call %Slot @t2_hdelete(%Slot %v8, %Str %v58)
  call void @t2_dup(%Slot %v60)
  br label %join9
else6:
  %v62 = load %Slot, %Slot* %v0
  %v63 = call %Slot @fi_Chalk_MOP_Class___DEFAULT_1(%Slot %v62)
  %v64 = load i1, i1* @t2_dying
  br i1 %v64, label %unwind7, label %cont8
unwind7:
  call void @t2_drop(%Slot %v63)
  %v66 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v66)
  ret %Slot %v66
cont8:
  br label %join9
join9:
  %v68 = phi %Slot [ %v60, %then5 ], [ %v63, %cont8 ]
  %v69 = call %Str @t2_str(i8* getelementptr ([31 x i8], [31 x i8]* @si_Chalk_MOP_Class_39, i64 0, i64 0), i64 30)
  call void @t2_hset(%Slot %v54, %Str %v69, %Slot %v68)
  %v71 = call %Str @t2_str(i8* getelementptr ([12 x i8], [12 x i8]* @si_Chalk_MOP_Class_40, i64 0, i64 0), i64 11)
  %v72 = call i1 @t2_hexists(%Slot %v8, %Str %v71)
  br i1 %v72, label %then10, label %else11
then10:
  %v73 = call %Slot @t2_hdelete(%Slot %v8, %Str %v71)
  call void @t2_dup(%Slot %v73)
  br label %join14
else11:
  %v75 = load %Slot, %Slot* %v0
  %v76 = call %Slot @fi_Chalk_MOP_Class___DEFAULT_2(%Slot %v75)
  %v77 = load i1, i1* @t2_dying
  br i1 %v77, label %unwind12, label %cont13
unwind12:
  call void @t2_drop(%Slot %v76)
  %v79 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v79)
  ret %Slot %v79
cont13:
  br label %join14
join14:
  %v81 = phi %Slot [ %v73, %then10 ], [ %v76, %cont13 ]
  %v82 = call %Str @t2_str(i8* getelementptr ([32 x i8], [32 x i8]* @si_Chalk_MOP_Class_41, i64 0, i64 0), i64 31)
  call void @t2_hset(%Slot %v54, %Str %v82, %Slot %v81)
  %v84 = call %Str @t2_str(i8* getelementptr ([4 x i8], [4 x i8]* @si_Chalk_MOP_Class_42, i64 0, i64 0), i64 3)
  %v85 = call i1 @t2_hexists(%Slot %v8, %Str %v84)
  br i1 %v85, label %then15, label %else16
then15:
  br label %join18
else16:
  %v86 = call %Str @t2_str(i8* getelementptr ([76 x i8], [76 x i8]* @si_Chalk_MOP_Class_43, i64 0, i64 0), i64 75)
  %v87 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_43.box to i64))
  %v88 = call %Slot @t2_concat_s(%Slot %v87, %Slot %v6)
  %v89 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_MOP_Class_35, i64 0, i64 0), i64 6)
  %v90 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_35.box to i64))
  %v91 = call %Slot @t2_concat_s(%Slot %v88, %Slot %v90)
  call void @t2_drop(%Slot %v88)
  %v93 = call %Slot @t2_concat_s(%Slot %v91, %Slot %v4)
  call void @t2_drop(%Slot %v91)
  %v95 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_MOP_Class_36, i64 0, i64 0), i64 2)
  %v96 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_36.box to i64))
  %v97 = call %Slot @t2_concat_s(%Slot %v93, %Slot %v96)
  call void @t2_drop(%Slot %v93)
  %v99 = call %Str @t2_slot_ustr_own(%Slot %v97)
  call void @t2_drop(%Slot %v97)
  %v101 = call %Str @t2_str(i8* getelementptr ([45 x i8], [45 x i8]* @si_Chalk_MOP_Class_44, i64 0, i64 0), i64 44)
  %v102 = call %Str @t2_die_msg(%Str %v99, %Str %v101)
  call void @t2_drop_str(%Str %v99)
  call void @t2_die_unwind(%Str %v102)
  %v105 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v105)
  ret %Slot %v105
dead17:
  unreachable
join18:
  %v107 = call %Slot @t2_hdelete(%Slot %v8, %Str %v84)
  %v108 = call %Str @t2_str(i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_MOP_Class_45, i64 0, i64 0), i64 23)
  call void @t2_dup(%Slot %v107)
  call void @t2_hset(%Slot %v54, %Str %v108, %Slot %v107)
  %v111 = call %Str @t2_str(i8* getelementptr ([9 x i8], [9 x i8]* @si_Chalk_MOP_Class_46, i64 0, i64 0), i64 8)
  %v112 = call i1 @t2_hexists(%Slot %v8, %Str %v111)
  br i1 %v112, label %then19, label %else20
then19:
  %v113 = call %Slot @t2_hdelete(%Slot %v8, %Str %v111)
  call void @t2_dup(%Slot %v113)
  br label %join23
else20:
  %v115 = load %Slot, %Slot* %v0
  %v116 = call %Slot @fi_Chalk_MOP_Class___DEFAULT_4(%Slot %v115)
  %v117 = load i1, i1* @t2_dying
  br i1 %v117, label %unwind21, label %cont22
unwind21:
  call void @t2_drop(%Slot %v116)
  %v119 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v119)
  ret %Slot %v119
cont22:
  br label %join23
join23:
  %v121 = phi %Slot [ %v113, %then19 ], [ %v116, %cont22 ]
  %v122 = call %Str @t2_str(i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_MOP_Class_47, i64 0, i64 0), i64 28)
  call void @t2_hset(%Slot %v54, %Str %v122, %Slot %v121)
  %v124 = call %Array* @t2_new_array()
  %v125 = call %Slot @t2_aref(%Array* %v124)
  %v126 = call %Str @t2_str(i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_MOP_Class_48, i64 0, i64 0), i64 26)
  call void @t2_dup(%Slot %v125)
  call void @t2_hset(%Slot %v54, %Str %v126, %Slot %v125)
  %v129 = call %Array* @t2_new_array()
  %v130 = call %Slot @t2_aref(%Array* %v129)
  %v131 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_MOP_Class_49, i64 0, i64 0), i64 27)
  call void @t2_dup(%Slot %v130)
  call void @t2_hset(%Slot %v54, %Str %v131, %Slot %v130)
  %v134 = call %Array* @t2_new_array()
  %v135 = call %Slot @t2_aref(%Array* %v134)
  %v136 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_50, i64 0, i64 0), i64 24)
  call void @t2_dup(%Slot %v135)
  call void @t2_hset(%Slot %v54, %Str %v136, %Slot %v135)
  %v139 = call %Array* @t2_new_array()
  %v140 = call %Slot @t2_aref(%Array* %v139)
  %v141 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_MOP_Class_51, i64 0, i64 0), i64 27)
  call void @t2_dup(%Slot %v140)
  call void @t2_hset(%Slot %v54, %Str %v141, %Slot %v140)
  %v144 = call %Array* @t2_new_array()
  %v145 = call %Slot @t2_aref(%Array* %v144)
  %v146 = call %Str @t2_str(i8* getelementptr ([34 x i8], [34 x i8]* @si_Chalk_MOP_Class_52, i64 0, i64 0), i64 33)
  call void @t2_dup(%Slot %v145)
  call void @t2_hset(%Slot %v54, %Str %v146, %Slot %v145)
  %v149 = call %Array* @t2_new_array()
  %v150 = call %Slot @t2_aref(%Array* %v149)
  %v151 = call %Str @t2_str(i8* getelementptr ([37 x i8], [37 x i8]* @si_Chalk_MOP_Class_53, i64 0, i64 0), i64 36)
  call void @t2_dup(%Slot %v150)
  call void @t2_hset(%Slot %v54, %Str %v151, %Slot %v150)
  %v154 = call %Array* @t2_new_array()
  %v155 = call %Slot @t2_aref(%Array* %v154)
  %v156 = call %Str @t2_str(i8* getelementptr ([31 x i8], [31 x i8]* @si_Chalk_MOP_Class_54, i64 0, i64 0), i64 30)
  call void @t2_dup(%Slot %v155)
  call void @t2_hset(%Slot %v54, %Str %v156, %Slot %v155)
  %v159 = call %Array* @t2_new_array()
  %v160 = call %Slot @t2_aref(%Array* %v159)
  %v161 = call %Str @t2_str(i8* getelementptr ([34 x i8], [34 x i8]* @si_Chalk_MOP_Class_55, i64 0, i64 0), i64 33)
  call void @t2_dup(%Slot %v160)
  call void @t2_hset(%Slot %v54, %Str %v161, %Slot %v160)
  %v164 = load %Slot, %Slot* %v0
  %v165 = call %Slot @fi_Chalk_MOP_Class___DEFAULT_13(%Slot %v164)
  %v166 = load i1, i1* @t2_dying
  br i1 %v166, label %unwind24, label %cont25
unwind24:
  call void @t2_drop(%Slot %v165)
  %v168 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v168)
  ret %Slot %v168
cont25:
  %v170 = call %Str @t2_str(i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_MOP_Class_25, i64 0, i64 0), i64 26)
  call void @t2_hset(%Slot %v54, %Str %v170, %Slot %v165)
  %v172 = call %Array* @t2_new_array()
  %v173 = call %Slot @t2_aref(%Array* %v172)
  %v174 = call %Str @t2_str(i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_MOP_Class_56, i64 0, i64 0), i64 28)
  call void @t2_dup(%Slot %v173)
  call void @t2_hset(%Slot %v54, %Str %v174, %Slot %v173)
  %v177 = call %Slot @t2_hnew()
  %v178 = call %Str @t2_str(i8* getelementptr ([30 x i8], [30 x i8]* @si_Chalk_MOP_Class_57, i64 0, i64 0), i64 29)
  call void @t2_dup(%Slot %v177)
  call void @t2_hset(%Slot %v54, %Str %v178, %Slot %v177)
  %v181 = load %Slot, %Slot* %v0
  %v182 = call %Slot @fi_Chalk_MOP_Class___DEFAULT_16(%Slot %v181)
  %v183 = load i1, i1* @t2_dying
  br i1 %v183, label %unwind26, label %cont27
unwind26:
  call void @t2_drop(%Slot %v182)
  %v185 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v185)
  ret %Slot %v185
cont27:
  %v187 = call %Str @t2_str(i8* getelementptr ([38 x i8], [38 x i8]* @si_Chalk_MOP_Class_58, i64 0, i64 0), i64 37)
  call void @t2_hset(%Slot %v54, %Str %v187, %Slot %v182)
  %v189 = load %Slot, %Slot* %v0
  %v190 = call %Slot @fi_Chalk_MOP_Class___DEFAULT_17(%Slot %v189)
  %v191 = load i1, i1* @t2_dying
  br i1 %v191, label %unwind28, label %cont29
unwind28:
  call void @t2_drop(%Slot %v190)
  %v193 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v193)
  ret %Slot %v193
cont29:
  %v195 = call %Str @t2_str(i8* getelementptr ([32 x i8], [32 x i8]* @si_Chalk_MOP_Class_59, i64 0, i64 0), i64 31)
  call void @t2_hset(%Slot %v54, %Str %v195, %Slot %v190)
  %v197 = load %Slot, %Slot* %v0
  %v198 = call %Slot @fi_Chalk_MOP_Class___DEFAULT_18(%Slot %v197)
  %v199 = load i1, i1* @t2_dying
  br i1 %v199, label %unwind30, label %cont31
unwind30:
  call void @t2_drop(%Slot %v198)
  %v201 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v201)
  ret %Slot %v201
cont31:
  %v203 = call %Str @t2_str(i8* getelementptr ([32 x i8], [32 x i8]* @si_Chalk_MOP_Class_60, i64 0, i64 0), i64 31)
  call void @t2_hset(%Slot %v54, %Str %v203, %Slot %v198)
  %v205 = call %Slot @t2_slot(i8 0, i64 0)
  %v206 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_MOP_Class_12, i64 0, i64 0), i64 27)
  call void @t2_hset(%Slot %v54, %Str %v206, %Slot %v205)
  %v208 = load %Slot, %Slot* %v0
  %v209 = call %Slot @fi_Chalk_MOP_Class___DEFAULT_20(%Slot %v208)
  %v210 = load i1, i1* @t2_dying
  br i1 %v210, label %unwind32, label %cont33
unwind32:
  call void @t2_drop(%Slot %v209)
  %v212 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v212)
  ret %Slot %v212
cont33:
  %v214 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_MOP_Class_13, i64 0, i64 0), i64 35)
  call void @t2_hset(%Slot %v54, %Str %v214, %Slot %v209)
  %v216 = call %Array* @t2_new_array()
  %v217 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v216, %Array* %v217)
  %v219 = call %Slot @t2_aref(%Array* %v216)
  %v220 = select i1 %v1, %Slot %v219, %Slot %v205
  call void @t2_dup(%Slot %v220)
  ret %Slot %v220
}

define internal %Slot @fi_Chalk_MOP_Class___INITFIELDS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_MOP_Class___INITFIELDS(%Array* %args)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_MOP_Class__assert_unsealed(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_MOP_Class_25, i64 0, i64 0), i64 26)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call i1 @t2_truth_slot(%Slot %v3)
  br i1 %v4, label %then1, label %else3
then1:
  %v5 = call %Str @t2_str(i8* getelementptr ([20 x i8], [20 x i8]* @si_Chalk_MOP_Class_26, i64 0, i64 0), i64 19)
  %v6 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_26.box to i64))
  %v7 = call %Slot @t2_concat_s(%Slot %v6, %Slot %a1)
  %v8 = call %Str @t2_str(i8* getelementptr ([19 x i8], [19 x i8]* @si_Chalk_MOP_Class_27, i64 0, i64 0), i64 18)
  %v9 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_27.box to i64))
  %v10 = call %Slot @t2_concat_s(%Slot %v7, %Slot %v9)
  call void @t2_drop(%Slot %v7)
  %v12 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_5, i64 0, i64 0), i64 24)
  %v13 = call %Slot @t2_hget(%Slot %a0, %Str %v12)
  %v14 = call %Slot @t2_concat_s(%Slot %v10, %Slot %v13)
  call void @t2_drop(%Slot %v10)
  %v16 = call %Str @t2_str(i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_MOP_Class_28, i64 0, i64 0), i64 5)
  %v17 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_28.box to i64))
  %v18 = call %Slot @t2_concat_s(%Slot %v14, %Slot %v17)
  call void @t2_drop(%Slot %v14)
  %v20 = call %Str @t2_str(i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_MOP_Class_29, i64 0, i64 0), i64 28)
  %v21 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_29.box to i64))
  %v22 = call %Slot @t2_concat_s(%Slot %v18, %Slot %v21)
  call void @t2_drop(%Slot %v18)
  %v24 = call %Str @t2_slot_ustr_own(%Slot %v22)
  call void @t2_drop(%Slot %v22)
  %v26 = call %Str @t2_str(i8* getelementptr ([37 x i8], [37 x i8]* @si_Chalk_MOP_Class_30, i64 0, i64 0), i64 36)
  %v27 = call %Str @t2_die_msg(%Str %v24, %Str %v26)
  call void @t2_drop_str(%Str %v24)
  call void @t2_die_unwind(%Str %v27)
  %v30 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v30)
  ret %Slot %v30
dead2:
  unreachable
else3:
  br label %join4
join4:
  %v32 = call %Array* @t2_new_array()
  %v33 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v32, %Array* %v33)
  %v35 = call %Slot @t2_aref(%Array* %v32)
  %v36 = call %Slot @t2_slot(i8 0, i64 0)
  %v37 = select i1 %v0, %Slot %v35, %Slot %v36
  call void @t2_dup(%Slot %v37)
  ret %Slot %v37
}

define internal %Slot @fi_Chalk_MOP_Class__assert_unsealed_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_MOP_Class_24, i64 0, i64 0), i64 35)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @fi_Chalk_MOP_Class__assert_unsealed(%Slot %a0, %Slot %a1)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_MOP_Class__refuse(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_MOP_Class_2, i64 0, i64 0), i64 28)
  %v3 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_2.box to i64))
  %v4 = call %Slot @t2_concat_s(%Slot %v3, %Slot %a0)
  %v5 = call %Str @t2_str(i8* getelementptr ([2 x i8], [2 x i8]* @si_Chalk_MOP_Class_3, i64 0, i64 0), i64 1)
  %v6 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_3.box to i64))
  %v7 = call %Slot @t2_concat_s(%Slot %v4, %Slot %v6)
  call void @t2_drop(%Slot %v4)
  %v9 = call %Str @t2_slot_str_own(%Slot %v7)
  call void @t2_drop(%Slot %v7)
  call void @t2_eprint(%Str %v9)
  call void @t2_drop_str(%Str %v9)
  %v13 = add i64 0, 1
  %v14 = add i64 0, 255
  call void @t2_exit(i64 %v14)
  unreachable
dead1:
  unreachable
}

define internal %Slot @fi_Chalk_MOP_Class__refuse_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 0, i64 1, i64 1, i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_MOP_Class_1, i64 0, i64 0), i64 26)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %r = call %Slot @fi_Chalk_MOP_Class__refuse(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class_declare_symbols(%Slot %a0, %Slot %a1, %Slot %a2) {
entry0:
  %v0 = call %Slot @t2_hnew()
  %v1 = call %Slot @t2_hnew()
  %v2 = load i1, i1* @t2_want
  %v3 = load i1, i1* @t2_void
  %v4 = call %Str @t2_str(i8* getelementptr ([16 x i8], [16 x i8]* @si_Chalk_MOP_Class_31, i64 0, i64 0), i64 15)
  %v5 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_31.box to i64))
  %v6 = add i1 0, 0
  %v7 = add i1 0, 1
  store i1 %v6, i1* @t2_want
  store i1 %v7, i1* @t2_void
  %v9 = call %Slot @fi_Chalk_MOP_Class__assert_unsealed(%Slot %a0, %Slot %v5)
  call void @t2_drop(%Slot %v9)
  %v11 = load i1, i1* @t2_dying
  br i1 %v11, label %unwind1, label %cont2
unwind1:
  %v12 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v12)
  ret %Slot %v12
cont2:
  call void @t2_dup(%Slot %a1)
  %v15 = call %Array* @t2_hpairs(%Slot %a1)
  call void @t2_dup(%Slot %a1)
  %v17 = call %Slot @t2_hderef_r(%Slot %a1)
  call void @t2_dup(%Slot %v17)
  %v19 = call %Array* @t2_hkeys(%Slot %v17)
  %v20 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v20, %Array* %v19)
  %v22 = add i64 0, 0
  br label %loop3
loop3:
  %v23 = phi i64 [ %v22, %cont2 ], [ %v35, %body4 ]
  %v24 = call i64 @t2_alen(%Array* %v20)
  %v25 = icmp sgt i64 %v24, %v23
  br i1 %v25, label %body4, label %exit5
body4:
  %v26 = call %Slot @t2_aget(%Array* %v20, i64 %v23)
  %v27 = call %Str @t2_slot_key(%Slot %v26)
  %v28 = call %Slot @t2_hget(%Slot %a1, %Str %v27)
  call void @t2_drop_str(%Str %v27)
  %v30 = call %Str @t2_slot_key(%Slot %v26)
  call void @t2_dup(%Slot %v28)
  call void @t2_hset(%Slot %v1, %Str %v30, %Slot %v28)
  call void @t2_drop_str(%Str %v30)
  %v34 = add i64 0, 1
  %v35 = add i64 %v23, %v34
  br label %loop3
exit5:
  %v36 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_MOP_Class_12, i64 0, i64 0), i64 27)
  call void @t2_dup(%Slot %v1)
  call void @t2_hset(%Slot %a0, %Str %v36, %Slot %v1)
  call void @t2_dup(%Slot %a2)
  %v40 = call %Array* @t2_aderef(%Slot %a2)
  br label %loop6
loop6:
  %v41 = phi i64 [ %v22, %exit5 ], [ %v50, %body7 ]
  %v42 = call i64 @t2_alen(%Array* %v40)
  %v43 = icmp sgt i64 %v42, %v41
  br i1 %v43, label %body7, label %exit8
body7:
  %v44 = add i64 0, 1
  %v45 = call %Slot @t2_box_i64(i64 %v44)
  %v46 = call %Slot @t2_aget(%Array* %v40, i64 %v41)
  %v47 = call %Str @t2_slot_key(%Slot %v46)
  call void @t2_hset(%Slot %v0, %Str %v47, %Slot %v45)
  call void @t2_drop_str(%Str %v47)
  %v50 = add i64 %v41, %v44
  br label %loop6
exit8:
  %v51 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_MOP_Class_13, i64 0, i64 0), i64 35)
  call void @t2_dup(%Slot %v0)
  call void @t2_hset(%Slot %a0, %Str %v51, %Slot %v0)
  %v54 = call %Array* @t2_new_array()
  %v55 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v54, %Array* %v55)
  %v57 = call %Slot @t2_aref(%Array* %v54)
  %v58 = call %Slot @t2_slot(i8 0, i64 0)
  %v59 = select i1 %v2, %Slot %v57, %Slot %v58
  call void @t2_dup(%Slot %v59)
  ret %Slot %v59
}

define internal %Slot @fi_Chalk_MOP_Class_declare_symbols_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 2, i64 2, i8* getelementptr ([35 x i8], [35 x i8]* @si_Chalk_MOP_Class_23, i64 0, i64 0), i64 34)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %a2 = call %Slot @t2_aget(%Array* %args, i64 2)
  %r = call %Slot @fi_Chalk_MOP_Class_declare_symbols(%Slot %a0, %Slot %a1, %Slot %a2)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_MOP_Class_has_symbol(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_MOP_Class_12, i64 0, i64 0), i64 27)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call i1 @t2_defined(%Slot %v3)
  br i1 %v4, label %then1, label %else2
then1:
  %v5 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_MOP_Class_13, i64 0, i64 0), i64 35)
  %v6 = call %Slot @t2_hget(%Slot %a0, %Str %v5)
  %v7 = call %Str @t2_slot_key(%Slot %a1)
  %v8 = call %Slot @t2_hget(%Slot %v6, %Str %v7)
  call void @t2_drop_str(%Str %v7)
  %v10 = call i1 @t2_truth_slot(%Slot %v8)
  %v11 = add i1 0, 0
  %v12 = icmp eq i1 %v10, %v11
  br label %join3
else2:
  br label %join3
join3:
  %v13 = phi i1 [ %v4, %else2 ], [ %v12, %then1 ]
  %v14 = add i1 0, 0
  %v15 = icmp eq i1 %v13, %v14
  br i1 %v15, label %then4, label %else5
then4:
  %v16 = call %Slot @t2_slot(i8 0, i64 0)
  br label %join9
else5:
  %v17 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_MOP_Class_12, i64 0, i64 0), i64 27)
  %v18 = call %Slot @t2_hget(%Slot %a0, %Str %v17)
  %v19 = call %Str @t2_slot_key(%Slot %a1)
  %v20 = call i1 @t2_hexists(%Slot %v18, %Str %v19)
  call void @t2_drop_str(%Str %v19)
  br i1 %v20, label %then6, label %else7
then6:
  %v22 = add i64 0, 1
  br label %join8
else7:
  %v23 = add i64 0, 0
  br label %join8
join8:
  %v24 = phi i64 [ %v22, %then6 ], [ %v23, %else7 ]
  %v25 = call %Slot @t2_box_i64(i64 %v24)
  br label %join9
join9:
  %v26 = phi %Slot [ %v16, %then4 ], [ %v25, %join8 ]
  call void @t2_dup(%Slot %v26)
  ret %Slot %v26
}

define internal %Slot @fi_Chalk_MOP_Class_has_symbol_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([30 x i8], [30 x i8]* @si_Chalk_MOP_Class_11, i64 0, i64 0), i64 29)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  %r = call %Slot @fi_Chalk_MOP_Class_has_symbol(%Slot %a0, %Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class_new(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $line
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1.s = alloca %HScalar  ; my $file
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v1.s
  %v1 = getelementptr %HScalar, %HScalar* %v1.s, i32 0, i32 1, i32 0
  %v2.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v2.s
  %v2 = getelementptr %HScalar, %HScalar* %v2.s, i32 0, i32 1, i32 0
  %v3 = load i1, i1* @t2_want
  %v4 = load i1, i1* @t2_void
  %v5 = add i64 0, 0
  %v6 = call %Slot @t2_aget(%Array* %a0, i64 %v5)
  %v7 = add i64 0, 1
  %v8 = call %Array* @t2_args_from(%Array* %a0, i64 %v7)
  %v9 = call %Slot @t2_hnew()
  call void @t2_dup(%Slot %v9)
  call void @t2_hfroma(%Slot %v9, %Array* %v8)
  %v12 = call %Slot @t2_hnew()
  %v13 = call %Str @t2_str(i8* getelementptr ([18 x i8], [18 x i8]* @si_Chalk_MOP_Class_32, i64 0, i64 0), i64 17)
  call void @t2_dup(%Slot %v12)
  %v15 = call %Slot @t2_bless(%Slot %v12, %Str %v13)
  call void @t2_dup(%Slot %v15)
  store %Slot %v15, %Slot* %v2
  %v18 = add i64 0, 0
  %v19 = call %Array* @t2_caller(i64 %v18)
  %v20 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v20, %Array* %v19)
  %v22 = add i64 0, 1
  %v23 = call %Slot @t2_aget(%Array* %v20, i64 %v22)
  call void @t2_dup(%Slot %v23)
  store %Slot %v23, %Slot* %v1
  %v26 = add i64 0, 2
  %v27 = call %Slot @t2_aget(%Array* %v20, i64 %v26)
  call void @t2_dup(%Slot %v27)
  store %Slot %v27, %Slot* %v0
  %v30 = call %Array* @t2_new_args()
  %v31 = call %Slot @t2_sref(%Slot* %v2)
  call void @t2_dup(%Slot %v31)
  call void @t2_apush_alias(%Array* %v30, %Slot %v31)
  call void @t2_dup(%Slot %v9)
  %v35 = call %Slot @t2_fresh(%Slot %v9)
  call void @t2_dup(%Slot %v35)
  call void @t2_apush_alias(%Array* %v30, %Slot %v35)
  %v38 = call %Slot @t2_sref(%Slot* %v1)
  call void @t2_dup(%Slot %v38)
  call void @t2_apush_alias(%Array* %v30, %Slot %v38)
  %v41 = call %Slot @t2_sref(%Slot* %v0)
  call void @t2_dup(%Slot %v41)
  call void @t2_apush_alias(%Array* %v30, %Slot %v41)
  %v44 = add i1 0, 0
  %v45 = add i1 0, 1
  store i1 %v44, i1* @t2_want
  store i1 %v45, i1* @t2_void
  %v47 = call %Slot @fi_Chalk_MOP_Class___INITFIELDS(%Array* %v30)
  call void @t2_drop(%Slot %v47)
  %v49 = load i1, i1* @t2_dying
  br i1 %v49, label %unwind1, label %cont2
unwind1:
  %v50 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v50)
  ret %Slot %v50
cont2:
  call void @t2_dup(%Slot %v9)
  %v53 = call i64 @t2_hcount(%Slot %v9)
  %v54 = call i1 @t2_truth_i64(i64 %v53)
  br i1 %v54, label %then3, label %else5
then3:
  %v55 = call %Str @t2_str(i8* getelementptr ([62 x i8], [62 x i8]* @si_Chalk_MOP_Class_61, i64 0, i64 0), i64 61)
  call void @t2_dup(%Slot %v9)
  %v57 = call %Array* @t2_hkeys(%Slot %v9)
  %v58 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_MOP_Class_62, i64 0, i64 0), i64 2)
  %v59 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_62.box to i64))
  %v60 = call %Slot @t2_join_s(%Slot %v59, %Array* %v57)
  %v61 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_61.box to i64))
  %v62 = call %Slot @t2_concat_s(%Slot %v61, %Slot %v60)
  call void @t2_drop(%Slot %v60)
  %v64 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_MOP_Class_63, i64 0, i64 0), i64 4)
  %v65 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_63.box to i64))
  %v66 = call %Slot @t2_concat_s(%Slot %v62, %Slot %v65)
  call void @t2_drop(%Slot %v62)
  %v68 = load %Slot, %Slot* %v1
  %v69 = call %Slot @t2_concat_s(%Slot %v66, %Slot %v68)
  call void @t2_drop(%Slot %v66)
  %v71 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_MOP_Class_35, i64 0, i64 0), i64 6)
  %v72 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_35.box to i64))
  %v73 = call %Slot @t2_concat_s(%Slot %v69, %Slot %v72)
  call void @t2_drop(%Slot %v69)
  %v75 = load %Slot, %Slot* %v0
  %v76 = call %Slot @t2_concat_s(%Slot %v73, %Slot %v75)
  call void @t2_drop(%Slot %v73)
  %v78 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_MOP_Class_36, i64 0, i64 0), i64 2)
  %v79 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_36.box to i64))
  %v80 = call %Slot @t2_concat_s(%Slot %v76, %Slot %v79)
  call void @t2_drop(%Slot %v76)
  %v82 = call %Str @t2_slot_ustr_own(%Slot %v80)
  call void @t2_drop(%Slot %v80)
  %v84 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_MOP_Class_64, i64 0, i64 0), i64 35)
  %v85 = call %Str @t2_die_msg(%Str %v82, %Str %v84)
  call void @t2_drop_str(%Str %v82)
  call void @t2_die_unwind(%Str %v85)
  %v88 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v88)
  ret %Slot %v88
dead4:
  unreachable
else5:
  br label %join6
join6:
  %v90 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v90)
  ret %Slot %v90
}

define internal %Slot @fi_Chalk_MOP_Class_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_MOP_Class_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

