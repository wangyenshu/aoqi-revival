// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.superstar
{
   public class UserFlowersInfo
   {
      
      public var userName:String;
      
      public var nickName:String;
      
      public var popularity:Number;
      
      public var charmValue:Number;
      
      public var sendValue:Number;
      
      private var _receiveRecords:Array;
      
      public function UserFlowersInfo()
      {
         super();
      }
      
      public static function parseServerResponce(param1:Object) : UserFlowersInfo
      {
         var _loc2_:UserFlowersInfo = new UserFlowersInfo();
         _loc2_.userName = String(param1.n);
         _loc2_.nickName = String(param1.nn);
         _loc2_.popularity = Number(param1.p);
         _loc2_.charmValue = Number(param1.cv);
         _loc2_.sendValue = Number(param1.sv);
         _loc2_._receiveRecords = param1.rl;
         return _loc2_;
      }
      
      public function get receiveRecords() : Array
      {
         return this._receiveRecords.concat();
      }
   }
}

