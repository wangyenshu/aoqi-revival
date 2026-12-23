// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.barrage
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   
   public class BarrageContainerVirtual extends Sprite
   {
      
      protected var _isStop:Boolean;
      
      protected var _barrageCreater:IBarrageCreater;
      
      public function BarrageContainerVirtual(param1:IBarrageCreater)
      {
         super();
         this._barrageCreater = param1;
      }
      
      public function init(param1:Array, param2:Number, param3:Number, param4:Number = 5, param5:int = 5, param6:Boolean = true) : void
      {
         throw new Error("抽象方法 init 需重新！");
      }
      
      public function stopBarrage(param1:Boolean = true) : void
      {
         throw new Error("抽象方法 stopBarrage 需重新！");
      }
      
      public function addBarrage(param1:DisplayObject) : void
      {
         throw new Error("抽象方法 addBarrage 需重新！");
      }
      
      public function addBarrageInfo(param1:String, param2:Boolean = true) : void
      {
         throw new Error("抽象方法 addBarrageInfo 需重新！");
      }
      
      public function get isStop() : Boolean
      {
         return this._isStop;
      }
   }
}

