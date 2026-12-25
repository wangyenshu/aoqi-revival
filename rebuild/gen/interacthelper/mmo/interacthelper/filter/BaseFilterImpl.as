// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.filter
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import mmo.common.AlignType;
   import mmo.common.DisplayUtil;
   import mmo.common.loader.LoadResUtil;
   import mmo.common.utils.panel.PanelEffect;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.interfaces.interacthelper.BaseFilter;
   import mmo.loader.LoaderContainer;
   
   public class BaseFilterImpl extends BaseFilter
   {
      
      protected var _clickHelper:*;
      
      public function BaseFilterImpl(param1:Boolean, param2:Function, param3:Sprite, param4:Function, param5:Function, param6:int = 0, param7:Boolean = false, param8:Number = 0, param9:Number = 0)
      {
         super(param1,param2,param3,param4,param5,param6,param7,param8,param9);
      }
      
      override public function showPanel() : void
      {
         var cls:String = getCls();
         var url:String = getUrl();
         LoadResUtil.downloadResHelper(url,cls,function(param1:MovieClip):void
         {
            _res = param1;
            if(_clickCall != null && _clickCall.length > 1)
            {
               _res.gotoAndStop(2);
            }
            else
            {
               _res.gotoAndStop(1);
            }
            initListener();
            if(_isWithClose)
            {
               ModalDialogManager.getInstance().addModalDialogWithChangLayer(_res);
            }
            else
            {
               LoaderContainer.instance.stage.addEventListener(MouseEvent.CLICK,onClickStage);
               if(_container == null)
               {
                  ModalDialogManager.getInstance().addModalDialog(_res,AlignType.NONE,PanelEffect.NONE,false,_x,_y);
               }
               else
               {
                  _res.x = _x;
                  _res.y = _y;
                  _container.addChild(_res);
               }
               if(_dispearMov)
               {
                  FilterHelper.setFilterMovie(_res);
               }
            }
            applyCallback(_showPanelEndFunc);
         });
      }
      
      private function onRemoved(param1:Event) : void
      {
         this.applyCallback(_disposeFunc);
         _res.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemoved);
         LoaderContainer.instance.stage.removeEventListener(MouseEvent.CLICK,this.onClickStage);
      }
      
      private function onClickStage(param1:MouseEvent) : void
      {
         this.onClose();
      }
      
      private function initListener() : void
      {
         _res.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemoved);
         this._clickHelper = new ClickHelper(_res);
         this._clickHelper.setStopImmediatePropagation(true);
         this._clickHelper.regClickFunc("btnClose",this.onClose);
         this._clickHelper.regClickFunc("close",this.onClose);
         this._clickHelper.regRegexFunc("type[0-9]+",function(param1:String):void
         {
            var _loc2_:int = parseInt(param1.split("type")[1]);
            onClick(_loc2_);
         });
         this._clickHelper.regRegexFunc("att[0-9]+",function(param1:String):void
         {
            var _loc2_:int = parseInt(param1.split("att")[1]);
            onClick(_loc2_);
         });
         this._clickHelper.regRegexFunc("job[0-9]+",function(param1:String):void
         {
            var _loc2_:int = parseInt(param1.split("job")[1]);
            onClickJob([_loc2_]);
         });
         this._clickHelper.regRegexFunc("job_[0-9]+(_[0-9]+)*",function(param1:String):void
         {
            var targetName:String = param1;
            onClickJob(targetName.split("_").slice(1).map(function(param1:String, ... rest):int
            {
               return parseInt(param1);
            }));
         });
      }
      
      private function onClick(param1:int) : void
      {
         this.applyCallback(_clickCall,[param1]);
         this.onClose();
      }
      
      private function onClickJob(param1:Array) : void
      {
         if(_clickCall != null)
         {
            if(_clickCall.length == 1)
            {
               _clickCall.apply(null,[param1[0]]);
            }
            else if(_clickCall.length == 2)
            {
               _clickCall.apply(null,[param1[0],param1]);
            }
         }
         this.onClose();
      }
      
      private function onClose() : void
      {
         var _loc1_:Boolean = false;
         if(_dispearMov)
         {
            LoaderContainer.instance.stage.removeEventListener(MouseEvent.CLICK,this.onClickStage);
         }
         if(_dispearMov)
         {
            _loc1_ = _container != null;
            FilterHelper.filterDisappearMovie(_res,_loc1_);
         }
         else
         {
            this.dispose();
         }
      }
      
      private function applyCallback(param1:Function, param2:* = null, param3:* = null) : void
      {
         if(param1 != null)
         {
            param1.apply(param3,param2);
         }
      }
      
      override public function dispose() : void
      {
         if(_container == null)
         {
            ModalDialogManager.getInstance().removeModalDialog(_res);
         }
         else
         {
            DisplayUtil.stopAndRemove(_res);
         }
      }
   }
}

