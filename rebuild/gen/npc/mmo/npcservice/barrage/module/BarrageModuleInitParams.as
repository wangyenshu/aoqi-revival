// LATER: decompiled from the live npc/npcservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.npcservice.barrage.module
{
   public class BarrageModuleInitParams
   {
      
      public var inputResX:Number;
      
      public var inputResY:Number;
      
      public var containerX:Number;
      
      public var containerY:Number;
      
      public var containerWidth:Number;
      
      public var containerHeight:Number;
      
      public function BarrageModuleInitParams(param1:Number, param2:Number, param3:Number, param4:Number, param5:Number = 0, param6:Number = 0)
      {
         super();
         this.inputResX = param1;
         this.inputResY = param2;
         this.containerX = param5;
         this.containerY = param6;
         this.containerHeight = param4;
         this.containerWidth = param3;
      }
      
      public function clone() : BarrageModuleInitParams
      {
         return new BarrageModuleInitParams(this.inputResX,this.inputResY,this.containerWidth,this.containerHeight,this.containerX,this.containerY);
      }
   }
}

