// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.dragonsoul
{
   public class UserDragonSoulInfo
   {
      
      private var _id:int = 0;
      
      private var _level:int = 0;
      
      private var _define:DragonSoulInfo;
      
      public function UserDragonSoulInfo(param1:int, param2:int, param3:DragonSoulInfo)
      {
         super();
         this._id = param1;
         this._level = param2;
         this._define = param3;
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      public function get level() : int
      {
         return this._level;
      }
      
      public function get define() : DragonSoulInfo
      {
         return this._define;
      }
      
      public function set level(param1:int) : void
      {
         this._level = param1;
      }
   }
}

