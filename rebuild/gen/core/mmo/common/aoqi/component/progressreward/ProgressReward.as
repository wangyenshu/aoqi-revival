// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.component.progressreward
{
   import com.fairygui.GComponent;
   import com.fairygui.GObject;
   import flash.display.SimpleButton;
   import mmo.common.UIEffectUtils;
   import mmo.common.aoqi.packer.ISetResPacker;
   import mmo.common.aoqi.packer.SetGResPacker;
   import mmo.common.aoqi.packer.SetResPacker;
   import mmo.common.unifiedicon.UnifiedIconLoader;
   import mmo.common.utils.tips.TipsManager;
   import mmo.play.dialog.InteractUtil;
   
   public class ProgressReward
   {
      
      private var _setPacker:ISetResPacker;
      
      private var _curValue:Number;
      
      private var _progressValue:Array;
      
      private var _frameValue:*;
      
      private var _isUnvisibleWhenFull:Boolean;
      
      public function ProgressReward(param1:*, param2:Array, param3:* = 100, param4:Boolean = false)
      {
         super();
         if(param1 is GComponent)
         {
            this._setPacker = new SetGResPacker(param1);
         }
         else
         {
            this._setPacker = new SetResPacker(param1);
         }
         this._progressValue = param2;
         this._frameValue = param3;
         this._isUnvisibleWhenFull = param4;
      }
      
      private function updateBar() : void
      {
         this._setPacker.setText("txtCurValue?",this._curValue);
         var _loc1_:* = this._setPacker.getChild("mcProgressBar");
         if(this._frameValue is Array)
         {
            if(this._setPacker is SetGResPacker)
            {
               (this._setPacker as SetGResPacker).setUnevenProgressBar(_loc1_,this._curValue,this._progressValue,this._frameValue);
            }
            else
            {
               InteractUtil.setUnregularProgressBar(_loc1_,this._curValue,this._progressValue,this._frameValue);
            }
         }
         else
         {
            this._setPacker.setProgressBar(_loc1_,this._curValue,this._progressValue[this._progressValue.length - 1]);
         }
      }
      
      public function setUnVisible() : void
      {
         this._setPacker.setVisible("",false);
      }
      
      public function updateState(param1:int, param2:Array) : void
      {
         var _loc4_:* = undefined;
         var _loc5_:Boolean = false;
         var _loc6_:GObject = null;
         if(this._isUnvisibleWhenFull && this.isAllRewardGet(param2))
         {
            this._setPacker.setVisible("",false);
            return;
         }
         this._setPacker.setVisible("",true);
         this._curValue = param1;
         var _loc3_:int = 0;
         while(_loc3_ < this._progressValue.length)
         {
            this._setPacker.setText("txtProgressValue_" + _loc3_ + "?",this._progressValue[_loc3_]);
            this._setPacker.setVisible("hasProgressGet_" + _loc3_ + "?",param2[_loc3_]);
            _loc4_ = this._setPacker.getChild("btnProgressGet_" + _loc3_);
            _loc5_ = true;
            if(_loc4_ is SimpleButton)
            {
               _loc5_ = false;
            }
            if(_loc5_)
            {
               _loc6_ = _loc4_.getChild("imgEffect");
            }
            if(Boolean(param2[_loc3_]))
            {
               if(Boolean(_loc6_))
               {
                  UIEffectUtils.clearBreathEffect(_loc6_);
                  _loc6_.visible = false;
               }
               else
               {
                  this._setPacker.setEnabled(_loc4_,false);
               }
            }
            else if(this._curValue >= this._progressValue[_loc3_])
            {
               if(Boolean(_loc6_))
               {
                  _loc6_.visible = true;
                  UIEffectUtils.addBreathEffect(_loc6_,{
                     "minScale":1,
                     "maxScale":1.2
                  });
               }
               else
               {
                  this._setPacker.setEnabled(_loc4_,true);
               }
            }
            else if(Boolean(_loc6_))
            {
               UIEffectUtils.clearBreathEffect(_loc6_);
               _loc6_.visible = false;
            }
            else
            {
               this._setPacker.setEnabled(_loc4_,false,"未达到领取条件");
            }
            _loc3_++;
         }
         this.updateBar();
      }
      
      public function setRewardTips(param1:Array) : void
      {
         var i:int = 0;
         var item:* = undefined;
         var tips:String = null;
         var bonusArr:Array = null;
         var oneSp:* = undefined;
         var arr:Array = param1;
         i = 0;
         while(i < arr.length)
         {
            item = arr[i];
            tips = "";
            if(item is String)
            {
               tips = item;
            }
            else if(Boolean(item.hasOwnProperty("desc")))
            {
               tips = item["desc"];
            }
            else if(Boolean(item.hasOwnProperty("name")))
            {
               tips = item["name"];
            }
            if(tips != "")
            {
               TipsManager.getInstance().addTips(this._setPacker.getChild("mcReward_" + i),tips);
            }
            else if(Boolean(item.hasOwnProperty("bonus")))
            {
               if(String(item["bonus"]).indexOf("#") > -1)
               {
                  bonusArr = String(item["bonus"]).split("#");
                  bonusArr.forEach(function(param1:String, param2:int, ... rest):*
                  {
                     var _loc4_:* = _setPacker.getChild("mcReward_" + i + "_" + param2);
                     if(Boolean(_loc4_))
                     {
                        UnifiedIconLoader.setIcon(_loc4_,param1,_loc4_.width);
                     }
                  });
               }
               else
               {
                  oneSp = this._setPacker.getChild("mcReward_" + i);
                  UnifiedIconLoader.setIcon(oneSp,item["bonus"],oneSp.width);
               }
            }
            i++;
         }
      }
      
      private function isAllRewardGet(param1:Array) : Boolean
      {
         var arr:Array = param1;
         return arr.every(function(param1:Boolean, ... rest):*
         {
            return param1;
         });
      }
   }
}

