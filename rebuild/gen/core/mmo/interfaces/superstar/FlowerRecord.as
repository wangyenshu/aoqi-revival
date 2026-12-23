// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.superstar
{
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.nicknamecard.INickNameCard;
   
   public class FlowerRecord
   {
      
      public var userName:String;
      
      public var nickName:String;
      
      public var flowerId:int;
      
      public var num:int;
      
      public var wishes:String;
      
      public var time:Date;
      
      public var nickNameCard:String;
      
      public function FlowerRecord()
      {
         super();
      }
      
      public static function parseServerResponce(param1:Object) : FlowerRecord
      {
         var _loc2_:FlowerRecord = new FlowerRecord();
         _loc2_.userName = String(param1.n);
         _loc2_.nickName = String(param1.nn);
         _loc2_.flowerId = int(param1.fi);
         _loc2_.num = int(param1.c);
         _loc2_.wishes = String(param1.w);
         _loc2_.time = new Date(param1.t);
         var _loc3_:INickNameCard = ServiceContainer.getService(INickNameCard);
         _loc2_.nickNameCard = _loc3_.getNickNameStrByStr(param1.nnc,false);
         return _loc2_;
      }
   }
}

