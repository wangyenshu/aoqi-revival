// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.reward
{
   import com.adobe.utils.StringUtil;
   import mmo.common.aoqi.reward.pet.ActPetPrize;
   import mmo.common.aoqi.reward.type.ActRewardType;
   import mmo.common.helper.ActUtil;
   import mmo.interfaces.strengthencombo.StrengthenComboItem;
   
   public class SimpleActReward extends ActReward
   {
      
      protected var _identifier:String;
      
      protected var _simpleParamsString:String;
      
      protected const SIMPLE_REGULAR_DELIM:String = ",";
      
      protected const SIMPLE_GROUP_DELIM:String = "|";
      
      protected const MATERIAL_AND_DELIM:String = "#";
      
      public function SimpleActReward(param1:int = 0, param2:int = 0, param3:String = "")
      {
         super(param1,param2,param3);
      }
      
      override protected function newOne(param1:int = 0, param2:int = 0, param3:String = "") : ActReward
      {
         return new SimpleActReward(param1,param2,param3);
      }
      
      public function initByStr(param1:String) : SimpleActReward
      {
         this._simpleParamsString = param1;
         this.handleSimpleString(this._simpleParamsString);
         return this;
      }
      
      override public function initConfig(param1:Object) : ActReward
      {
         var key:String = null;
         var value:* = undefined;
         var config:Object = param1;
         var trimKey:Function = function(param1:String):String
         {
            return StringUtil.trim(param1);
         };
         this._simpleParamsString = "";
         for(key in config)
         {
            value = config[key];
            key = trimKey(key);
            switch(key)
            {
               case "index":
                  _index = parseInt(value);
                  break;
               case "serverIndex":
                  _serverIndex = parseInt(value);
                  break;
               case "basicDescription":
                  _basicDescription = value;
                  break;
               case "simpleParams":
                  this._simpleParamsString = value;
                  break;
               default:
                  _fragmentCollection.tryAddAny(key,value);
            }
         }
         this.handleSimpleString(this._simpleParamsString);
         return this;
      }
      
      private function handleSimpleString(param1:String) : void
      {
         var materialS:Array = null;
         var arrayInfos:Array = null;
         var arrayCounter:Array = null;
         var strTemp:String = null;
         var i:int = 0;
         var index:int = 0;
         var num:int = 0;
         var raceStr:String = null;
         var race:int = 0;
         var isSecond:Boolean = false;
         var simpleStr:String = param1;
         if(this.selfHandle(simpleStr))
         {
            return;
         }
         this._identifier = this.takeStr(simpleStr);
         if(this._identifier == "Choice")
         {
            this.handleChoice(simpleStr.split(this.SIMPLE_GROUP_DELIM).slice(1));
         }
         else if(this._identifier == "Combine")
         {
            this.handleCombine(simpleStr.split(this.SIMPLE_GROUP_DELIM).slice(1));
         }
         else if(this._identifier == "Material" || this._identifier == "BatchMaterial")
         {
            materialS = this.takeStr(simpleStr,1).split(this.MATERIAL_AND_DELIM);
            if(materialS.length == 1)
            {
               setRelatedItem(materialS[0]);
            }
            else
            {
               _rewardType = ActRewardType.COMBO_AND;
               arrayInfos = [];
               arrayCounter = [];
               i = 0;
               while(i < materialS.length)
               {
                  strTemp = materialS[i];
                  index = arrayInfos.indexOf(strTemp);
                  if(index < 0)
                  {
                     arrayInfos.push(strTemp);
                     arrayCounter.push(1);
                  }
                  else
                  {
                     arrayCounter[index] += 1;
                  }
                  i++;
               }
               i = 0;
               while(i < arrayInfos.length)
               {
                  num = int(arrayCounter[i]);
                  if(num > 1)
                  {
                     arrayInfos[i] = arrayInfos[i] + ":" + num;
                  }
                  i++;
               }
               _possessedRewards = arrayInfos.map(function(param1:String, param2:int, ... rest):*
               {
                  var _loc4_:* = newOne(param2,_serverIndex);
                  _loc4_.setRelatedItem(param1);
                  return _loc4_;
               });
            }
         }
         else if(this._identifier == "PetOpen")
         {
            setRelatedPet(this.takeInt(simpleStr,1),ActPetPrize.PET_OPEN);
         }
         else if(this._identifier == "PetGain")
         {
            setRelatedPet(this.takeInt(simpleStr,1),ActPetPrize.PET_GAIN);
         }
         else if(this._identifier == "PetSkinBuy")
         {
            setRelatedPet(this.takeInt(simpleStr,1),ActPetPrize.PET_GAIN);
         }
         else if(this._identifier == "PetEnhanceGain")
         {
            raceStr = this.takeStr(simpleStr,3);
            race = parseInt(this.removeExtra(raceStr));
            isSecond = this.takeBool(raceStr,true);
            setRelatedPet(race,isSecond ? ActPetPrize.PET_AS_ITEM : ActPetPrize.PET_GAIN);
         }
         else if(this._identifier == "CommonEnhancePrize")
         {
            this.setSimpleStrengthenCombo(simpleStr);
         }
         else if(this._identifier == "CompensateMaterial")
         {
            this.setSimpleCompensate(simpleStr);
         }
         else if(this._identifier == "ChoiceCompensate")
         {
            this.setChoiceCompensate(simpleStr);
         }
      }
      
      protected function selfHandle(param1:String) : Boolean
      {
         return false;
      }
      
      protected function handleChoice(param1:Array) : void
      {
         var children:Array = param1;
         if(children.length == 2)
         {
            if(this.takeStr(children[0]) == "CommonEnhancePrize" && this.takeStr(children[1]) == "Material")
            {
               this.setSimpleStrengthenCombo(children[0],this.takeStr(children[1],1));
               return;
            }
         }
         _rewardType = ActRewardType.FUSION_OR;
         _possessedRewards = children.map(function(param1:String, param2:int, ... rest):*
         {
            return newOne(param2,_serverIndex).initConfig({"simpleParams":param1});
         });
      }
      
      protected function handleCombine(param1:Array) : void
      {
         var children:Array = param1;
         _rewardType = ActRewardType.COMBO_AND;
         _possessedRewards = children.map(function(param1:String, param2:int, ... rest):*
         {
            return newOne(param2,_serverIndex).initConfig({"simpleParams":param1});
         });
      }
      
      private function setSimpleStrengthenCombo(param1:String, param2:String = "") : void
      {
         var connector:String;
         var racesStr:String;
         var races:Array = null;
         var sStr:String = param1;
         var compensationStr:String = param2;
         var partRace:String = this.takeStr(sStr,4);
         var excluded:Boolean = this.takeBool(partRace,false);
         races = [];
         this.removeExtra(partRace).split("#").forEach(function(param1:String, ... rest):void
         {
            var rStr:String = param1;
            var _:Array = rest;
            var race:int = parseInt(rStr);
            if(rStr.match(/^\d+@sb$/) != null)
            {
               ActUtil.petDataService.getPetEvoLinkAllRaceIds([race],false).forEach(function(param1:int, ... rest):void
               {
                  races.push(param1);
               });
            }
            else
            {
               races.push(race);
            }
         });
         connector = excluded ? "-" : "#";
         racesStr = connector + races.join(connector);
         setRelatedStrengthen(StrengthenComboItem.createByString(this.takeStr(sStr,3),compensationStr).autoFillDisplayType(),racesStr);
      }
      
      private function setSimpleCompensate(param1:String) : void
      {
         _rewardType = ActRewardType.COMPENSATE;
         var _loc2_:Array = param1.split(this.SIMPLE_REGULAR_DELIM);
         _possessedRewards = [this.newOne(0).initConfig({"simpleParams":_loc2_.slice(3).join(this.SIMPLE_REGULAR_DELIM)}),this.newOne(1).initConfig({"simpleParams":"Material," + this.takeStr(param1,1)}).setCompensation()];
      }
      
      private function setChoiceCompensate(param1:String) : void
      {
         var _loc2_:Array = param1.split(this.SIMPLE_REGULAR_DELIM).slice(1).join(this.SIMPLE_REGULAR_DELIM).split(this.SIMPLE_GROUP_DELIM);
         this.handleChoice(_loc2_.slice(1));
         _rewardType = ActRewardType.FUSION_OR;
         _possessedRewards.push(this.newOne(_possessedRewards.length).initConfig({"simpleParams":"Material," + _loc2_[0]}).setCompensation());
      }
      
      private function takeStr(param1:String, param2:int = 0, param3:String = ",") : String
      {
         return param1.split(param3)[param2];
      }
      
      private function takeInt(param1:String, param2:int = 0, param3:String = ",") : int
      {
         return parseInt(param1.split(param3)[param2]);
      }
      
      private function removeExtra(param1:String, param2:String = ":") : String
      {
         return param1.split(param2)[0];
      }
      
      private function takeBool(param1:String, param2:Boolean, param3:String = ":") : Boolean
      {
         var _loc4_:String = null;
         if(param1.indexOf(param3) >= 0)
         {
            _loc4_ = param1.split(param3)[1];
            return _loc4_.toLowerCase() == "true";
         }
         return param2;
      }
   }
}

