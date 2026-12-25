// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.filter
{
   import com.fairygui.GButton;
   import mmo.common.AlignType;
   import mmo.common.aoqi.packer.ISetResPacker;
   import mmo.common.aoqi.packer.SetResPackerFactory;
   import mmo.common.helper.ActUtil;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.petcollection.IPetRaceFilter;
   import mmo.petcollectionv4.filter.checker.PsychicsChecker;
   import mmo.petcollectionv4.filter.group.IPcv4PetFilterGroup;
   import mmo.petcollectionv4.filter.group.Pcv4AttributeFilterGroup;
   import mmo.petcollectionv4.filter.group.Pcv4EntryFilterGroup;
   import mmo.petcollectionv4.filter.group.Pcv4EraFilterGroup;
   import mmo.petcollectionv4.filter.group.Pcv4JobFilterGroup;
   import mmo.petcollectionv4.filter.group.Pcv4QualityFilterGroup;
   import mmo.petcollectionv4.filter.panel.Pcv4GroupFilterPanel;
   import mmo.petcollectionv4.update.Pcv4StableConfig;
   import mmo.play.globalfunctions.forSvc;
   
   public class Pcv4RaceFilter implements IPetRaceFilter
   {
      
      private var _setResPacker:ISetResPacker;
      
      private var _clickHelper:ClickHelper;
      
      private var _launch:Function;
      
      private var _filterPacks:Array;
      
      public function Pcv4RaceFilter(param1:*, param2:Function)
      {
         super();
         this._setResPacker = SetResPackerFactory.newInstance(param1);
         this._setResPacker.enabledThrowError = false;
         this._clickHelper = new ClickHelper(this._setResPacker.getChild(""));
         this._launch = param2;
         this.init();
      }
      
      public function isAcceptable(param1:int) : Boolean
      {
         var item:PetDictionaryDataItem = null;
         var raceId:int = param1;
         var pddSvc:IPetDictionaryDataService = forSvc(IPetDictionaryDataService);
         item = pddSvc.getDataItemByRaceId(raceId);
         return this._filterPacks.every(function(param1:Pcv4FilterPack, ... rest):Boolean
         {
            return param1.output(item);
         });
      }
      
      public function hasSelected(param1:int) : Boolean
      {
         var pack:Pcv4FilterPack = null;
         var packIndex:int = param1;
         if(packIndex >= 0 && packIndex < this._filterPacks.length)
         {
            pack = this._filterPacks[packIndex];
            return pack.logics.some(function(param1:IPcv4PetFilterGroup, ... rest):Boolean
            {
               return param1.isAnySelected();
            });
         }
         return false;
      }
      
      public function getSelectedPsychicsRaceIds() : Array
      {
         var _loc3_:IPcv4PetFilterGroup = null;
         var _loc4_:PsychicsChecker = null;
         var _loc1_:Array = [];
         var _loc2_:Pcv4FilterPack = this._filterPacks[4];
         for each(_loc3_ in _loc2_.logics)
         {
            for each(_loc4_ in _loc3_.getCheckers())
            {
               if(_loc4_.isSelected())
               {
                  _loc1_.push(_loc4_.raceId);
               }
            }
         }
         return _loc1_;
      }
      
      public function hasAnySelected() : Boolean
      {
         return this._filterPacks.some(function(param1:Pcv4FilterPack, ... rest):Boolean
         {
            var pack:Pcv4FilterPack = param1;
            var _:Array = rest;
            return pack.logics.some(function(param1:IPcv4PetFilterGroup, ... rest):Boolean
            {
               return param1.isAnySelected();
            });
         });
      }
      
      public function resetAllSelections() : void
      {
         this._filterPacks.forEach(function(param1:Pcv4FilterPack, ... rest):void
         {
            var pack:Pcv4FilterPack = param1;
            var _:Array = rest;
            pack.logics.forEach(function(param1:IPcv4PetFilterGroup, ... rest):void
            {
               param1.clearAll();
            });
         });
         this.onSelectOver();
      }
      
      public function dispose() : void
      {
         if(Boolean(this._clickHelper))
         {
            this._clickHelper.dispose();
            this._clickHelper = null;
         }
         this._setResPacker = null;
         this._launch = null;
         this._filterPacks = null;
      }
      
      private function init() : void
      {
         this.generatePacks();
         this.addListeners();
         this.updateStates();
      }
      
      private function generatePacks() : void
      {
         this._filterPacks = [];
         this._filterPacks.push(new Pcv4FilterPack().addGroups(Pcv4StableConfig.FILTER_ATTRIBUTES,Pcv4AttributeFilterGroup));
         this._filterPacks.push(new Pcv4FilterPack().addGroups(Pcv4StableConfig.FILTER_JOBS,Pcv4JobFilterGroup));
         this._filterPacks.push(new Pcv4FilterPack().addGroups(Pcv4StableConfig.FILTER_QUALITY,Pcv4QualityFilterGroup).addGroups(Pcv4StableConfig.FILTER_ERA,Pcv4EraFilterGroup));
         this._filterPacks.push(new Pcv4FilterPackEntries().addGroups(Pcv4StableConfig.FILTER_ENTRY,Pcv4EntryFilterGroup));
         this._filterPacks.push(new Pcv4FilterPackPsychics());
      }
      
      private function addListeners() : void
      {
         this._clickHelper.regClickFuncWithTarget("btnFilter",function(param1:*):void
         {
            var _loc2_:int = parseInt(param1.parent.name.split("_")[1]);
            onChoosing(_loc2_);
         });
         this._clickHelper.regRegexFunc("btnPack_[0-9]",function(param1:String):void
         {
            var _loc2_:int = parseInt(param1.split("_")[1]);
            onChoosing(_loc2_);
         });
         this._clickHelper.regClickFunc("btnReset",function():void
         {
            resetAllSelections();
         });
      }
      
      private function updateStates() : void
      {
         this._setResPacker.setVisible("btnReset",this.hasAnySelected());
         this._filterPacks.forEach(function(param1:Pcv4FilterPack, param2:int, ... rest):void
         {
            var _loc4_:* = _setResPacker.getChild("btnPack_" + param2);
            if(Boolean(_loc4_) && _loc4_ instanceof GButton)
            {
               _setResPacker.setFrame(_loc4_,hasSelected(param2) ? 2 : 1);
            }
         });
      }
      
      private function onChoosing(param1:int) : void
      {
         new Pcv4GroupFilterPanel(param1,this._filterPacks,this.onSelectOver).show(AlignType.FULL_SCREEN);
      }
      
      private function onSelectOver() : void
      {
         this.updateStates();
         ActUtil.applyCallback(this._launch);
      }
   }
}

