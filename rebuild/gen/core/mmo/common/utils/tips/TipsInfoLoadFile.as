// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.tips
{
   import flash.display.InteractiveObject;
   import flash.system.ApplicationDomain;
   
   public class TipsInfoLoadFile extends TipsInfo
   {
      
      private var _customFile:String;
      
      private var _customClass:String;
      
      private var _params:Object;
      
      private var _domain:ApplicationDomain;
      
      private var _isConstPoint:Boolean;
      
      public function TipsInfoLoadFile(param1:InteractiveObject, param2:String, param3:String, param4:Object, param5:ApplicationDomain = null, param6:uint = 0, param7:Class = null, param8:Boolean = false, param9:String = "")
      {
         this._customFile = param2;
         this._customClass = param3;
         this._params = param4;
         this._domain = param5;
         this._isConstPoint = param8;
         super(param1,"",param6,0,param7,TipsRemoveType.STOP_AND_REMOVE,false,param9);
      }
      
      public function get fileName() : String
      {
         return this._customFile;
      }
      
      public function get className() : String
      {
         return this._customClass;
      }
      
      public function get params() : Object
      {
         return this._params;
      }
      
      public function get domain() : ApplicationDomain
      {
         return this._domain;
      }
      
      public function get isConstPoint() : Boolean
      {
         return this._isConstPoint;
      }
   }
}

