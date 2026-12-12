# 21aug22 Software Lab. Alexander Burger

(test T (pool (tmp "db") (2 3)))

### extern ###
(test NIL (extern (box)))
(test *DB (extern "1"))


### ext? ###
(test *DB (ext? *DB))
(test NIL (ext? 'abc))
(test NIL (ext? "abc"))
(test NIL (ext? 123))


### touch ###
(test *DB (touch *DB))
(rollback)


### id ###
(test *DB (id 1))
(test 1 (id *DB))
(let I (id 3 4)
   (test (3 . 4) (id I T)) )


### wipe ###
(set *DB (1 2 3 4))
(put *DB 'a 1)
(put *DB 'b 2)
(test (1 2 3 4) (val *DB))
(test '((2 . b) (1 . a)) (getl *DB))
(wipe *DB)
(test (1 2 3 4) (val *DB))
(test '((2 . b) (1 . a)) (getl *DB))
(rollback)


### lieu ###
(test NIL (lieu *DB))
(test *DB (val *DB) (lieu *DB))
(rollback)


### commit rollback ###
(let (X (new 1)  Y (new 2))
   (set X 1  Y 2)
   (commit)
   (test 1 (val X))
   (test 2 (val Y))
   (set X 111)
   (set Y 222)
   (test 111 (val X))
   (test 222 (val Y))
   (rollback)
   (test 1 (val X))
   (test 2 (val Y)) )


### mark ###
(test NIL (mark *DB))
(test NIL (mark *DB T))
(test T (mark *DB))
(test T (mark *DB 0))
(test NIL (mark *DB))


### dbck ###
(test NIL (dbck))

(rollback)


### pool journal log ###
(test T (pool (tmp "tdb") (2) (tmp "tjnl") (tmp "tlog")))
(let X (new T)
   (put X 'a 1)
   (commit)
   (test X (seq *DB))
   (test NIL (lock))
   (test NIL (lock X))
   (test 1 (pool2 (tmp "tdb") (get X 'a)))
   (zap X)
   (commit)
   (test X (cadr (free 1))) )
(test T (journal (tmp "tjnl")))
(let F (open (tmp "tdb@"))
   (test 2 (cdr (blk F 0)))
   (test '(NIL) (blk F 1 2))
   (close F) )


### db errors ###
(test "Bad DB file" (catch '("Bad DB file") (new 9)))
(test "External symbol expected" (catch '("External symbol expected") (id 'a)))
(out (tmp "tjnl2") (wr 64))
(test "Bad Journal" (catch '("Bad Journal") (journal (tmp "tjnl2"))))


### log restore ###
(out (tmp "tlog2") (wr 1 2 3))
(test T (pool (tmp "tdb") (2) NIL (tmp "tlog2")))
(let B (in (tmp "tdb@") (make (do 512 (link (rd 1)))))
   (out (tmp "tlog3")
      (wr 0 0 64 0 0 0 0 0)
      (apply wr (tail 256 B))
      (wr 255 255) ) )
(test T (pool (tmp "tdb") (2) NIL (tmp "tlog3")))
(out (tmp "tdb2") (wr 0))
(test "DB read" (catch '("DB read") (pool (tmp "tdb2"))))
(pool)
