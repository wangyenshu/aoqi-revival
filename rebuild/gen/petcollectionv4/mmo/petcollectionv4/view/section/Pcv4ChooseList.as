// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.view.section
{
   import com.fairygui.GComponent;
   import mmo.common.dialog.common.strategy.PageComponentStrategy;
   import mmo.common.helper.ActUtil;
   import mmo.petcollectionv4.controller.Pcv4Controller;
   import mmo.petcollectionv4.model.IPcv4Model;
   import mmo.petcollectionv4.model.Pcv4Behalf;
   import mmo.petcollectionv4.other.Pcv4Util;
   import mmo.play.globalfunctions.V2A;
   
   public class Pcv4ChooseList extends Pcv4ResWrap
   {
      
      private static const NUM:int = 20;
      
      private var _launch:Function;
      
      protected var _pageComS:PageComponentStrategy = null;
      
      protected var _model:IPcv4Model = Pcv4Controller.instance().getModel();
      
      protected var _sourceV:Vector.<Pcv4Behalf>;
      
      protected var _afterSource:Array;
      
      protected var _linkedBehalf:Pcv4Behalf = null;
      
      public function Pcv4ChooseList(param1:GComponent, param2:Function, param3:Vector.<Pcv4Behalf>)
      {
         super(param1);
         this._launch = param2;
         this._sourceV = param3;
         this._afterSource = V2A(this._sourceV);
         this.initComponents();
      }
      
      override protected function initClickMap(param1:Object) : void
      {
         var map:Object = param1;
         super.initClickMap(map);
         map["~I~spCell"] = function(param1:int):void
         {
            link(getX(param1),false);
         };
      }
      
      override protected function initComponents() : void
      {
         super.initComponents();
         this._pageComS = new PageComponentStrategy(this._afterSource,this.onDataChanged,NUM);
         this._pageComS.init(res.getChild(""));
      }
      
      public function selectRace(param1:int) : void
      {
         var race:int = param1;
         this._sourceV.forEach(function(param1:Pcv4Behalf, ... rest):void
         {
            if(param1.raceId == race)
            {
               link(param1);
            }
         });
      }
      
      public function link(param1:Pcv4Behalf, param2:Boolean = true) : void
      {
         var _loc3_:int = 0;
         if(Boolean(param1) && this._sourceV.indexOf(param1) == -1)
         {
            param1 = null;
         }
         if(this._linkedBehalf == null && param1 == null)
         {
            param1 = this._sourceV[0];
         }
         if(this._linkedBehalf == param1 || param1 == null)
         {
            return;
         }
         this._linkedBehalf = param1;
         ActUtil.applyCallback(this._launch,[this._linkedBehalf]);
         if(param2)
         {
            _loc3_ = this.countPage(this._afterSource,this._linkedBehalf);
            if(_loc3_ > 0)
            {
               this._pageComS.setCurrentPage(_loc3_);
               return;
            }
         }
         this.refreshContents();
      }
      
      protected function onDataChanged(param1:Array) : void
      {
         this.refreshContents();
      }
      
      protected function refreshContents(param1:Boolean = true) : void
      {
         var _loc3_:String = null;
         var _loc4_:Pcv4Behalf = null;
         var _loc2_:int = 0;
         while(_loc2_ < NUM)
         {
            _loc3_ = "spCell_" + _loc2_;
            _loc4_ = this.getX(_loc2_);
            if(!_loc4_)
            {
               res.setVisible(_loc3_);
            }
            else
            {
               res.setVisible(_loc3_,true);
               res.setVisible([_loc3_,"spChosen"],_loc4_ == this._linkedBehalf);
               if(param1)
               {
                  Pcv4Util.setPetIcon(res.getChild([_loc3_,"spContainer"]),_loc4_.raceId);
                  res.setVisible([_loc3_,"spHot"],this._model.isHotPet(_loc4_.raceId));
                  res.setEnabled(res.getChild([_loc3_,"spContainer"]),this._model.hasGotPet(_loc4_.raceId),null);
                  res.setVisible([_loc3_,"spGimmick"],_loc4_.gimmick != "");
                  res.setText([_loc3_,"spGimmick","txt"],_loc4_.gimmick);
               }
            }
            _loc2_++;
         }
      }
      
      protected function getX(param1:int) : Pcv4Behalf
      {
         if(param1 >= this._pageComS.getCurrentPageData().length)
         {
            return null;
         }
         return this._pageComS.getCurrentPageData()[param1];
      }
      
      protected function countPage(param1:Array, param2:Pcv4Behalf) : int
      {
         var _loc3_:int = param1.indexOf(param2);
         if(_loc3_ > 0)
         {
            return Math.floor(_loc3_ / NUM) + 1;
         }
         return 0;
      }
      
      override public function dispose() : void
      {
         if(Boolean(this._pageComS))
         {
            this._pageComS.dispose();
            this._pageComS = null;
         }
         this._launch = null;
         this._model = null;
         this._sourceV = null;
         this._afterSource = null;
         this._linkedBehalf = null;
         super.dispose();
      }
   }
}

