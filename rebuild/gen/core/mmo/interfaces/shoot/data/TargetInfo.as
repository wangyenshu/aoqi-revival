// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.shoot.data
{
   import flash.display.DisplayObject;
   import flash.geom.Point;
   import mmo.interfaces.shoot.IMoveableTarget;
   
   public class TargetInfo
   {
      
      private var _target:DisplayObject;
      
      private var _targetName:String;
      
      private var _targetType:int;
      
      private var _point:Point;
      
      public function TargetInfo(param1:DisplayObject, param2:String, param3:int, param4:Point = null)
      {
         super();
         this._target = param1;
         this._targetName = param2;
         this._targetType = param3;
         this._point = param4;
      }
      
      public function get target() : DisplayObject
      {
         return this._target;
      }
      
      public function get targetName() : String
      {
         return this._targetName;
      }
      
      public function get targetType() : int
      {
         return this._targetType;
      }
      
      public function get point() : Point
      {
         var _loc1_:IMoveableTarget = null;
         if(this._target is IMoveableTarget)
         {
            _loc1_ = this._target as IMoveableTarget;
            return new Point(_loc1_.x,_loc1_.y);
         }
         if(this._point == null)
         {
            return new Point(this._target.x,this._target.y);
         }
         return this._point;
      }
      
      public function set point(param1:Point) : void
      {
         this._point = param1;
      }
   }
}

