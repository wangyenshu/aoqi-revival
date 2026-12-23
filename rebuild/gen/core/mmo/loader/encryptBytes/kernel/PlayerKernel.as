// LATER: decompiled from the live loader (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.loader.encryptBytes.kernel
{
   import flash.utils.ByteArray;
   import mmo.loader.encryptBytes.CModule;
   import mmo.loader.encryptBytes.vfs.FileHandle;
   import mmo.loader.encryptBytes.vfs.PathUtils;
   import mmo.loader.encryptBytes.yield;
   import mmo.loader.encryptBytes.kernel.IKernel;
   import mmo.loader.encryptBytes.kernel.KernelConstants;
   import mmo.loader.encryptBytes.kernel.PlayerKernel;

   public class PlayerKernel implements IKernel
   {
      public function PlayerKernel()
      {
         
      }
      public function read(param1:int, param2:int, param3:int, param4:int) : int
      {
         return 0;
      }
      public function write(param1:int, param2:int, param3:int, param4:int) : int
      {
         return 0;
      }
      public function writev(param1:int, param2:int, param3:int, param4:int) : int
      {
         return 0;
      }
      public function readv(param1:int, param2:int, param3:int, param4:int) : int
      {
         return 0;
      }
      public function open(param1:int, param2:int, param3:int, param4:int) : int
      {
         return 0;
      }
      public function close(param1:int, param2:int) : int
      {
         return 0;
      }
      public function mkdir(param1:int, param2:int, param3:int) : int
      {
         return 0;
      }
      public function stat(param1:int, param2:int, param3:int) : int
      {
         return 0;
      }
      public function fstat(param1:int, param2:int, param3:int) : int
      {
         return 0;
      }
      public function lstat(param1:int, param2:int, param3:int) : int
      {
         return 0;
      }
      public function lseek(param1:int, param2:int, param3:int, param4:int, param5:int) : Object
      {
         return null;
      }
      public function rmdir(param1:int, param2:int) : int
      {
         return 0;
      }
      public function unlink(param1:int, param2:int) : int
      {
         return 0;
      }
      public function fcntl(param1:int, param2:int, param3:int, param4:int) : int
      {
         return 0;
      }
      public function ioctl(param1:int, param2:int, param3:int, param4:int) : int
      {
         return 0;
      }
      public function getdirentries(param1:int, param2:int, param3:int, param4:int, param5:int) : int
      {
         return 0;
      }
      public function dup(param1:int, param2:int) : int
      {
         return 0;
      }
      public function dup2(param1:int, param2:int, param3:int) : int
      {
         return 0;
      }
      public function rename(param1:int, param2:int, param3:int) : int
      {
         return 0;
      }
      public function access(param1:int, param2:int, param3:int) : int
      {
         return 0;
      }
      public function issetugid(param1:int) : int
      {
         return 0;
      }
      public function seteuid(param1:int, param2:int) : int
      {
         return 0;
      }
      public function geteuid(param1:int) : int
      {
         return 0;
      }
      public function setreuid(param1:int, param2:int, param3:int) : int
      {
         return 0;
      }
      public function getuid(param1:int) : int
      {
         return 0;
      }
      public function getpid(param1:int) : int
      {
         return 0;
      }
      public function setegid(param1:int, param2:int) : int
      {
         return 0;
      }
      public function getgid(param1:int) : int
      {
         return 0;
      }
      public function __getcwd(param1:int, param2:int, param3:int) : int
      {
         return 0;
      }
      public function nanosleep(param1:int, param2:int, param3:int) : int
      {
         return 0;
      }
      public function clock_gettime(param1:int, param2:int, param3:int) : int
      {
         return 0;
      }
      public function sigprocmask(param1:int, param2:int, param3:int, param4:int) : int
      {
         return 0;
      }
      public function fork(param1:int) : int
      {
         return 0;
      }
      public function wait4(param1:int, param2:int, param3:int, param4:int, param5:int) : int
      {
         return 0;
      }
      public function link(param1:int, param2:int, param3:int) : int
      {
         return 0;
      }
      public function chdir(param1:int, param2:int) : int
      {
         return 0;
      }
      public function fchdir(param1:int, param2:int) : int
      {
         return 0;
      }
      public function chmod(param1:int, param2:int, param3:int) : int
      {
         return 0;
      }
      public function chown(param1:int, param2:int, param3:int, param4:int) : int
      {
         return 0;
      }
      public function setuid(param1:int, param2:int) : int
      {
         return 0;
      }
      public function sync(param1:int) : void
      {
         
      }
      public function kill(param1:int, param2:int, param3:int) : int
      {
         return 0;
      }
      public function getppid(param1:int) : int
      {
         return 0;
      }
      public function pipe(param1:int, param2:int) : int
      {
         return 0;
      }
      public function getegid(param1:int) : int
      {
         return 0;
      }
      public function revoke(param1:int, param2:int) : int
      {
         return 0;
      }
      public function symlink(param1:int, param2:int, param3:int) : int
      {
         return 0;
      }
      public function umask(param1:int, param2:int) : int
      {
         return 0;
      }
      public function chroot(param1:int, param2:int) : int
      {
         return 0;
      }
      public function msync(param1:int, param2:int, param3:int, param4:int) : int
      {
         return 0;
      }
      public function vfork(param1:int) : int
      {
         return 0;
      }
      public function getgroups(param1:int, param2:int, param3:int) : int
      {
         return 0;
      }
      public function setgroups(param1:int, param2:int, param3:int) : int
      {
         return 0;
      }
      public function getpgrp(param1:int) : int
      {
         return 0;
      }
      public function setpgid(param1:int, param2:int, param3:int) : int
      {
         return 0;
      }
      public function getdtablesize(param1:int) : int
      {
         return 0;
      }
      public function fsync(param1:int, param2:int) : int
      {
         return 0;
      }
      public function setpriority(param1:int, param2:int, param3:int, param4:int) : int
      {
         return 0;
      }
      public function socket(param1:int, param2:int, param3:int, param4:int) : int
      {
         return 0;
      }
      public function getpriority(param1:int, param2:int, param3:int) : int
      {
         return 0;
      }
      public function setsockopt(param1:int, param2:int, param3:int, param4:int, param5:int, param6:int) : int
      {
         return 0;
      }
      public function listen(param1:int, param2:int, param3:int) : int
      {
         return 0;
      }
      public function sigsuspend(param1:int, param2:int) : int
      {
         return 0;
      }
      public function getrusage(param1:int, param2:int, param3:int) : int
      {
         return 0;
      }
      public function getsockopt(param1:int, param2:int, param3:int, param4:int, param5:int, param6:int) : int
      {
         return 0;
      }
      public function fchown(param1:int, param2:int, param3:int, param4:int) : int
      {
         return 0;
      }
      public function fchmod(param1:int, param2:int, param3:int) : int
      {
         return 0;
      }
      public function setregid(param1:int, param2:int, param3:int) : int
      {
         return 0;
      }
      public function mkfifo(param1:int, param2:int, param3:int) : int
      {
         return 0;
      }
      public function shutdown(param1:int, param2:int, param3:int) : int
      {
         return 0;
      }
      public function socketpair(param1:int, param2:int, param3:int, param4:int, param5:int) : int
      {
         return 0;
      }
      public function setsid(param1:int) : int
      {
         return 0;
      }
      public function setgid(param1:int, param2:int) : int
      {
         return 0;
      }
      public function pathconf(param1:int, param2:int, param3:int) : int
      {
         return 0;
      }
      public function fpathconf(param1:int, param2:int, param3:int) : int
      {
         return 0;
      }
      public function getpgid(param1:int, param2:int) : int
      {
         return 0;
      }
      public function semget(param1:int, param2:int, param3:int, param4:int) : int
      {
         return 0;
      }
      public function msgget(param1:int, param2:int, param3:int) : int
      {
         return 0;
      }
      public function msgsnd(param1:int, param2:int, param3:int, param4:int, param5:int) : int
      {
         return 0;
      }
      public function msgrcv(param1:int, param2:int, param3:int, param4:int, param5:int, param6:int) : int
      {
         return 0;
      }
      public function shmdt(param1:int, param2:int) : int
      {
         return 0;
      }
      public function shmget(param1:int, param2:int, param3:int, param4:int) : int
      {
         return 0;
      }
      public function lchown(param1:int, param2:int, param3:int, param4:int) : int
      {
         return 0;
      }
      public function getsid(param1:int, param2:int) : int
      {
         return 0;
      }
      public function sched_yield(param1:int) : int
      {
         return 0;
      }
      public function sched_get_priority_max(param1:int, param2:int) : int
      {
         return 0;
      }
      public function sched_get_priority_min(param1:int, param2:int) : int
      {
         return 0;
      }
      public function sigpending(param1:int, param2:int) : int
      {
         return 0;
      }
      public function sigwait(param1:int, param2:int, param3:int) : int
      {
         return 0;
      }
      public function shm_unlink(param1:int, param2:int) : int
      {
         return 0;
      }
      public function pselect(param1:int, param2:int, param3:int, param4:int, param5:int, param6:int, param7:int) : int
      {
         return 0;
      }
   }
}
