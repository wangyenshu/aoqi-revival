// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.shoot.data
{
   public class ShootInfo
   {
      
      public var key:String;
      
      public var from:String;
      
      public var cardId:int;
      
      public var target:String;
      
      public var targetType:int;
      
      public var x:int;
      
      public var y:int;
      
      public var roomId:int;
      
      public var collect:Boolean = false;
      
      public var mine:Object = null;
      
      public function ShootInfo()
      {
         super();
      }
      
      public function parse(param1:Object) : *
      {
         this.key = param1.key;
         this.from = param1.from;
         this.cardId = param1.cardId;
         this.target = param1.target;
         this.targetType = param1.targetType;
         this.x = param1.x;
         this.y = param1.y;
         this.roomId = param1.roomId;
         this.mine = param1.mine;
         if(Boolean(param1.mine))
         {
            this.collect = true;
         }
      }
      
      public function toString() : String
      {
         return "key:" + this.key + ", from:" + this.from + ", cardId:" + this.cardId + ", target:" + this.target + ", targetType:" + this.targetType + ", x:" + this.x + ", y:" + this.y + ", roomId:" + this.roomId;
      }
   }
}

