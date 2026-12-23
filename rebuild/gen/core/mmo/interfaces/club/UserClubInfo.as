// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.club
{
   public class UserClubInfo
   {
      
      public var userName:String;
      
      public var nickName:String;
      
      public var clubType:int;
      
      public var layer:int;
      
      public function UserClubInfo()
      {
         super();
      }
      
      public static function parseServerResponce(param1:Object) : UserClubInfo
      {
         var _loc2_:UserClubInfo = new UserClubInfo();
         _loc2_.userName = String(param1.un);
         _loc2_.nickName = String(param1.nn);
         return _loc2_;
      }
   }
}

