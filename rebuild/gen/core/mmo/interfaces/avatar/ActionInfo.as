// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.avatar
{
   import mmo.interfaces.movestate.MoveStateType;
   
   public class ActionInfo
   {
      
      public static const ddzn:String = "ddzn";
      
      public static const uuzn:String = "uuzn";
      
      public static const ldzn:String = "ldzn";
      
      public static const rdzn:String = "rdzn";
      
      public static const llzn:String = "llzn";
      
      public static const rrzn:String = "rrzn";
      
      public static const luzn:String = "luzn";
      
      public static const ruzn:String = "ruzn";
      
      public static const ddwn:String = "ddwn";
      
      public static const uuwn:String = "uuwn";
      
      public static const ldwn:String = "ldwn";
      
      public static const rdwn:String = "rdwn";
      
      public static const llwn:String = "llwn";
      
      public static const rrwn:String = "rrwn";
      
      public static const luwn:String = "luwn";
      
      public static const ruwn:String = "ruwn";
      
      public static const ddsn:String = "ddsn";
      
      public static const uusn:String = "uusn";
      
      public static const ldsn:String = "ldsn";
      
      public static const rdsn:String = "rdsn";
      
      public static const lusn:String = "lusn";
      
      public static const rusn:String = "rusn";
      
      public static const ddzr:String = "ddzr";
      
      public static const uuzr:String = "uuzr";
      
      public static const ldzr:String = "ldzr";
      
      public static const rdzr:String = "rdzr";
      
      public static const llzr:String = "llzr";
      
      public static const rrzr:String = "rrzr";
      
      public static const luzr:String = "luzr";
      
      public static const ruzr:String = "ruzr";
      
      public static const ddwr:String = "ddwr";
      
      public static const uuwr:String = "uuwr";
      
      public static const ldwr:String = "ldwr";
      
      public static const rdwr:String = "rdwr";
      
      public static const llwr:String = "llwr";
      
      public static const rrwr:String = "rrwr";
      
      public static const luwr:String = "luwr";
      
      public static const ruwr:String = "ruwr";
      
      public static const ddsr:String = "ddsr";
      
      public static const uusr:String = "uusr";
      
      public static const ldsr:String = "ldsr";
      
      public static const rdsr:String = "rdsr";
      
      public static const lusr:String = "lusr";
      
      public static const rusr:String = "rusr";
      
      public static const ddzf:String = "ddzf";
      
      public static const uuzf:String = "uuzf";
      
      public static const ldzf:String = "ldzf";
      
      public static const rdzf:String = "rdzf";
      
      public static const llzf:String = "llzf";
      
      public static const rrzf:String = "rrzf";
      
      public static const luzf:String = "luzf";
      
      public static const ruzf:String = "ruzf";
      
      public static const ddwf:String = "ddwf";
      
      public static const uuwf:String = "uuwf";
      
      public static const ldwf:String = "ldwf";
      
      public static const rdwf:String = "rdwf";
      
      public static const llwf:String = "llwf";
      
      public static const rrwf:String = "rrwf";
      
      public static const luwf:String = "luwf";
      
      public static const ruwf:String = "ruwf";
      
      public static const ddsf:String = "ddsf";
      
      public static const uusf:String = "uusf";
      
      public static const ldsf:String = "ldsf";
      
      public static const rdsf:String = "rdsf";
      
      public static const lusf:String = "lusf";
      
      public static const rusf:String = "rusf";
      
      public static const AllActions:Array = [ddzn,uuzn,ldzn,rdzn,llzn,rrzn,luzn,ruzn,ddwn,uuwn,ldwn,rdwn,llwn,rrwn,luwn,ruwn,ddsn,uusn,ldsn,rdsn,lusn,rusn,ddzr,uuzr,ldzr,rdzr,llzr,rrzr,luzr,ruzr,ddwr,uuwr,ldwr,rdwr,llwr,rrwr,luwr,ruwr,ddsr,uusr,ldsr,rdsr,lusr,rusr,ddzf,uuzf,ldzf,rdzf,llzf,rrzf,luzf,ruzf,ddwf,uuwf,ldwf,rdwf,llwf,rrwf,luwf,ruwf,ddsf,uusf,ldsf,rdsf,lusf,rusf];
      
      public var action:String;
      
      public var row:int;
      
      public var length:int;
      
      public var delay:int;
      
      public var isStandMovie:Boolean = false;
      
      public var repeatStartCol:int = 0;
      
      public var rotate:int = 0;
      
      public function ActionInfo(param1:String, param2:int, param3:int, param4:int = 0)
      {
         super();
         this.action = param1;
         this.row = param2;
         this.length = param3;
         this.delay = param4;
      }
      
      public static function isStandardAction(param1:String) : Boolean
      {
         if(param1 == null || param1.length != 4)
         {
            return false;
         }
         if(AllActions.indexOf(param1) != -1)
         {
            return true;
         }
         return false;
      }
      
      public static function getMoveStateTypeByAction(param1:String) : String
      {
         if(param1 == null || param1.length != 4)
         {
            return MoveStateType.NULL;
         }
         var _loc2_:* = AllActions.indexOf(param1);
         if(_loc2_ == -1)
         {
            return MoveStateType.NULL;
         }
         if(_loc2_ < 22)
         {
            return MoveStateType.WALK;
         }
         if(_loc2_ < 44)
         {
            return MoveStateType.RIDE;
         }
         return MoveStateType.FLY;
      }
      
      public static function getInstance(param1:String, param2:int, param3:int, param4:int, param5:int = 0, param6:int = 0) : ActionInfo
      {
         var _loc7_:ActionInfo = new ActionInfo(param1,param2,param3,param4);
         _loc7_.rotate = param5;
         _loc7_.repeatStartCol = param6;
         return _loc7_;
      }
      
      public static function getStandMovieIntance(param1:String, param2:int, param3:int = 0) : ActionInfo
      {
         var _loc4_:ActionInfo = getInstance(param1,param2,1,0);
         _loc4_.isStandMovie = true;
         _loc4_.rotate = param3;
         return _loc4_;
      }
   }
}

