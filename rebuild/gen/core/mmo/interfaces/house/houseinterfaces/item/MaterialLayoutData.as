// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.house.houseinterfaces.item
{
   public class MaterialLayoutData
   {
      
      public var houseId:int;
      
      public var key:int;
      
      public var x:int;
      
      public var y:int;
      
      public var angle:int;
      
      public var extData:Object;
      
      public function MaterialLayoutData(param1:int, param2:int, param3:int, param4:int, param5:int, param6:Object)
      {
         super();
         this.houseId = param1;
         this.key = param2;
         this.x = param3;
         this.y = param4;
         this.angle = param5;
         this.extData = param6;
      }
      
      public function clone() : MaterialLayoutData
      {
         return new MaterialLayoutData(this.houseId,this.key,this.x,this.y,this.angle,this.extData);
      }
      
      public function toString() : String
      {
         return "houseId：" + this.houseId + " key：" + this.key + " x：" + this.x + " y：" + this.y + " angle：" + this.angle + " extdata：" + (this.extData == null ? "" : this.extData.toString());
      }
   }
}

