// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.core
{
   import mmo.common.AlignType;
   
   public class AQGPanelSafe extends AQGPanel
   {
      
      protected static function SCALE_MODE_DEFAULT():*
      {
      }
      protected static function SCALE_MODE_FULL():*
      {
      }
      protected static function SCALE_MODE_VERTICAL(param1:Number = 0):*
      {
         var offsetX:Number = param1;
         return function():*
         {
            return [SCALE_MODE_VERTICAL,offsetX];
         };
      }
      protected static function SCALE_MODE_CENTER():*
      {
      }
      private var _scaleMode:Function = SCALE_MODE_DEFAULT;
      
      public function AQGPanelSafe(param1:String, param2:String)
      {
         super(param1,param2,true);
      }
      
      protected function setScaleMode(param1:Function) : void
      {
         this._scaleMode = param1;
         if(this._scaleMode != SCALE_MODE_DEFAULT)
         {
            this.alignType = AlignType.NONE;
         }
      }
      
      override protected function initComponents() : void
      {
         var _loc1_:Array = null;
         var _loc2_:Number = NaN;
         if(this._scaleMode != SCALE_MODE_DEFAULT)
         {
            if(this._scaleMode == SCALE_MODE_FULL)
            {
               if(res.width >= 960 && res.height >= 560)
               {
                  setScale(960 / res.width,560 / res.height);
               }
            }
            else if(this._scaleMode == SCALE_MODE_CENTER)
            {
               setScale(1,1);
               res.x = -(1136 - 960) / 2;
               res.y = -(640 - 560) / 2;
            }
            else
            {
               _loc1_ = this._scaleMode.call();
               if(_loc1_[0] != SCALE_MODE_VERTICAL)
               {
                  throw new Error("No support scale mode: " + _loc1_[0].toString());
               }
               if(res.width >= 960 && res.height >= 560)
               {
                  _loc2_ = 560 / res.height;
                  setScale(_loc2_,_loc2_);
                  res.x = _loc1_[1];
               }
            }
         }
         super.initComponents();
      }
   }
}

