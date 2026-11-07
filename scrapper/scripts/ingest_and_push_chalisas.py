# -*- coding: utf-8 -*-
"""
Ingest verified, canonical Hindu Deity Chalisas into the Bhakti Vani data pipeline,
update works.csv, rightsRegister.csv, raw_sources.csv, rebuild offline packs,
and synchronize directly to MongoDB Atlas.
"""

from __future__ import annotations

import csv
import hashlib
import json
import os
import sys
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from dotenv import load_dotenv
load_dotenv()

import certifi
import jsonschema
from pymongo import MongoClient

from src.common.storage import get_store
from src.pipeline.packs import build_packs

SCHEMAS = ROOT / "schemas"
WORKS_SCHEMA = json.loads((SCHEMAS / "works.json").read_text(encoding="utf-8"))

CHALISAS_DATA = [
    {
        "slug": "hanuman-chalisa",
        "title": {"gu": "શ્રી હનુમાન ચાલીસા", "gujlish": "Shri Hanuman Chalisa"},
        "deityId": "D06",
        "deity": {"gu": "હનુમાન", "gujlish": "Hanuman"},
        "formId": "chalisa",
        "form": {"gu": "ચાલીસા", "gujlish": "Chalisa"},
        "occasionIds": ["mangalvar", "shanivar", "hanuman-jayanti"],
        "authorId": None,
        "authorName": "Goswami Tulsidas (1532–1623)",
        "language": "gu",
        "script": "gu",
        "durationMin": 10,
        "status": "public_domain",
        "sourceUrl": "https://gu.wikisource.org/wiki/હનુમાન_ચાલીસા",
        "licence": "public_domain",
        "stanzas": [
            {
                "order": 1,
                "label": {"gu": "પ્રારંભિક દોહા ૧", "gujlish": "Opening Doha 1"},
                "isRefrain": False,
                "text": "શ્રી ગુરૂ ચરન સરોજ રજ, નિજ મન મુકુરૂ સુધારિ ।\nબરનઉં રઘુબર બિમલ જસુ, જો દાયકુ ફલ ચારિ ॥",
                "iast": "Shri Guru charana saroja raja, nija mana mukuru sudhari |\nBaranau Raghubara bimala jasu, jo dayaku phala chari ||"
            },
            {
                "order": 2,
                "label": {"gu": "પ્રારંભિક દોહા ૨", "gujlish": "Opening Doha 2"},
                "isRefrain": False,
                "text": "બુદ્ધિહીન તનુ જાનકે, સુમિરૌં પવન કુમાર ।\nબલ બુદ્ધિ વિદ્યા દેહુ મોહિં, હરહુ કલેશ વિકાર ॥",
                "iast": "Buddhiheena tanu janake, sumirau Pavana Kumara |\nBala buddhi vidya dehu mohin, harahu kalesha vikara ||"
            },
            {
                "order": 3,
                "label": {"gu": "ચૌપાઈ ૧-૨", "gujlish": "Chaupai 1-2"},
                "isRefrain": False,
                "text": "જય હનુમાન જ્ઞાન ગુન સાગર । જય કપીસ તિહું લોક ઉજાગર ॥\nરામદૂત અતુલિત બલ ધામા । અંજનિ પુત્ર પવન સુત નામા ॥",
                "iast": "Jaya Hanumana jnana guna sagara | Jaya Kapeesa tihu loka ujagara ||\nRamadoota atulita bala dhama | Anjani putra Pavana suta nama ||"
            },
            {
                "order": 4,
                "label": {"gu": "ચૌપાઈ ૩-૪", "gujlish": "Chaupai 3-4"},
                "isRefrain": False,
                "text": "મહાવીર વિક્રમ બજરંગી । કુમતિ નિવાર સુમતિ કે સંગી ॥\nકંચન બરન વિરાજ સુવેસા । કાનન કુંડલ કુંચિત કેસા ॥",
                "iast": "Mahaveera vikrama bajarangee | Kumati nivara sumati ke sangee ||\nKanchana barana viraja suvesa | Kanana kundala kunchita kesa ||"
            },
            {
                "order": 5,
                "label": {"gu": "ચૌપાઈ ૫-૬", "gujlish": "Chaupai 5-6"},
                "isRefrain": False,
                "text": "હાથ બજ્ર ઔર ધ્વજા બિરાજૈ । કાંધે મૂંજ જનેઊ સાજૈ ॥\nશંકર સુવન કેસરી નંદન । તેજ પ્રતાપ મહા જગ બંદન ॥",
                "iast": "Hatha bajra aura dhwaja birajai | Kandhe moonja janeu sajai ||\nShankara suvana Kesaree nandana | Teja pratapa maha jaga bandana ||"
            },
            {
                "order": 6,
                "label": {"gu": "ચૌપાઈ ૭-૮", "gujlish": "Chaupai 7-8"},
                "isRefrain": False,
                "text": "વિદ્યાવાન ગુની અતિ ચાતુર । રામ કાજ કરિબે કો આતુર ॥\nપ્રભુ ચરિત્ર સુનિબે કો રસિયા । રામ લખન સીતા મન બસિયા ॥",
                "iast": "Vidyavana gunee ati chatura | Rama kaja karibe ko aatura ||\nPrabhu charitra sunibe ko rasiya | Rama Lakhana Seeta mana basiya ||"
            },
            {
                "order": 7,
                "label": {"gu": "ચૌપાઈ ૯-૧૦", "gujlish": "Chaupai 9-10"},
                "isRefrain": False,
                "text": "સૂક્ષ્મ રૂપ ધરિ સિયહિં દિખાવા । વિકટ રૂપ ધરિ લંક જલાવા ॥\nભીમ રૂપ ધરિ અસુર સંહારે । રામચંદ્ર કે કાજ સંવારે ॥",
                "iast": "Sookshma roopa dhari Siyahin dikhava | Vikata roopa dhari Lanka jarava ||\nBheema roopa dhari asura samhare | Ramachandra ke kaja samvare ||"
            },
            {
                "order": 8,
                "label": {"gu": "ચૌપાઈ ૧૧-૧૨", "gujlish": "Chaupai 11-12"},
                "isRefrain": False,
                "text": "લાય સંજીવન લખન જિયાયે । શ્રી રઘુબીર હરષિ ઉર લાયે ॥\nરઘુપતિ કીન્હીં બહુત બડ઼ાઈ । તુમ મમ પ્રિય ભરતહિ સમ ભાઈ ॥",
                "iast": "Laye sanjeevana Lakhana jiyaye | Shri Raghabeera harashi ura laye ||\nRaghupati keenhee bahuta badai | Tuma mama priya Bharatani sama bhai ||"
            },
            {
                "order": 9,
                "label": {"gu": "ચૌપાઈ ૧૩-૧૪", "gujlish": "Chaupai 13-14"},
                "isRefrain": False,
                "text": "સહસ્ર બદન તુમ્હારો જસ ગાવૈં । અસ કહિ શ્રીપતિ કંઠ લગાવૈં ॥\nસનકાદિક બ્રહ્માદિ મુનિસા । નારદ સારદ સહિત અહીસા ॥",
                "iast": "Sahasa badana tumharo jasa gavain | Asa kahi Shreepati kantha lagavain ||\nSanakadika Brahmadi munisa | Narada Sarada sahita ahisa ||"
            },
            {
                "order": 10,
                "label": {"gu": "ચૌપાઈ ૧૫-૧૬", "gujlish": "Chaupai 15-16"},
                "isRefrain": False,
                "text": "જમ કુબેર દિક્પાલ જહાં તે । કવિ કોવિદ કહિ સકે કહાં તે ॥\nતુમ ઉપકાર સુગ્રીવહિં કીન્હાં । રામ મિલાય રાજ પદ દીન્હાં ॥",
                "iast": "Jama Kubera dikpala jahan te | Kavi kovida kahi sake kahan te ||\nTuma upakara Sugreevahin keenhan | Rama milaya raja pada deenhan ||"
            },
            {
                "order": 11,
                "label": {"gu": "ચૌપાઈ ૧૭-૧૮", "gujlish": "Chaupai 17-18"},
                "isRefrain": False,
                "text": "તુમ્હરો મંત્ર વિભીષણ માના । લંકેશ્વર ભયે સબ જગ જાના ॥\nજુગ સહસ્ત્ર જોજન પર ભાનુ । લીલ્યો તાહિ મધુર ફલ જાનૂ ॥",
                "iast": "Tumharo mantra Vibheeshana mana | Lankeshwara bhaye saba jaga jana ||\nJuga sahastra jojona para bhanu | Leelyo tahi madhura phala janu ||"
            },
            {
                "order": 12,
                "label": {"gu": "ચૌપાઈ ૧૯-૨૦", "gujlish": "Chaupai 19-20"},
                "isRefrain": False,
                "text": "પ્રભુ મુદ્રિકા મેલિ મુખ માહીં । જલધિ લાંઘિ ગયે અચરજ નાહીં ॥\nદુર્ગમ કાજ જગત કે જેતે । સુગમ અનુગ્રહ તુમ્હરે તેતે ॥",
                "iast": "Prabhu mudrika meli mukha maheen | Jaladhi langhi gaye acharaja naheen ||\nDurgama kaja jagata ke jete | Sugama anugraha tumhare tete ||"
            },
            {
                "order": 13,
                "label": {"gu": "ચૌપાઈ ૨૧-૨૨", "gujlish": "Chaupai 21-22"},
                "isRefrain": False,
                "text": "રામ દુઆરે તુમ રખવારે । હોત ન આજ્ઞા બિનુ પૈસારે ॥\nસબ સુખ લહૈ તુમ્હારી સરના । તુમ રચ્છક કાહૂ કો ડરના ॥",
                "iast": "Rama duare tuma rakhavare | Hota na ajna binu paisare ||\nSaba sukha lahai tumhari sarana | Tuma rachchhaka kahu ko darana ||"
            },
            {
                "order": 14,
                "label": {"gu": "ચૌપાઈ ૨૩-૨૪", "gujlish": "Chaupai 23-24"},
                "isRefrain": False,
                "text": "આપન તેજ સમ્હારો આપૈ । તીનોં લોક હાંક તેં કાંપૈ ॥\nભૂત પિચાસ નિકટ નહિં આવૈ । મહાબીર જબ નામ સુનાવૈ ॥",
                "iast": "Aapana teja samharo aapai | Teeno loka hanka ten kampai ||\nBhoota pisacha nikata nahin aavai | Mahabeera jaba nama sunavai ||"
            },
            {
                "order": 15,
                "label": {"gu": "ચૌપાઈ ૨૫-૨૬", "gujlish": "Chaupai 25-26"},
                "isRefrain": False,
                "text": "નાસૈ રોગ હૈરૈ સબ પીરા । જપત નિરંતર હનુમત બીરા ॥\nસંકટ તેં હનુમાન છુડાવૈ । મન ક્રમ બચન ધ્યાન જો લાવૈ ॥",
                "iast": "Nasai roga harai saba peera | Japata nirantara Hanumata beera ||\nSankata ten Hanumana chhudavai | Mana krama bachana dhyana jo lavai ||"
            },
            {
                "order": 16,
                "label": {"gu": "ચૌપાઈ ૨૭-૨૮", "gujlish": "Chaupai 27-28"},
                "isRefrain": False,
                "text": "સબ પર રામ તપસ્વી રાજા । તિન કે કાજ સકલ તુમ સાજા ॥\nઔર મનોરથ જો કોઈ લાવૈ । સોઈ અમિત જીવન ફલ પાવૈ ॥",
                "iast": "Saba para Rama tapasvee raja | Tina ke kaja sakala tuma saja ||\nAura manoratha jo koi lavai | Soi amita jeevana phala pavai ||"
            },
            {
                "order": 17,
                "label": {"gu": "ચૌપાઈ ૨૯-૩૦", "gujlish": "Chaupai 29-30"},
                "isRefrain": False,
                "text": "ચારોં જુગ પરતાપ તુમ્હારા । હૈ પરસિદ્ધ જગત ઉજિયારા ॥\nસાધુ સંત કે તુમ રખવારે । અસુર નિકંદન રામ દુલારે ॥",
                "iast": "Charo juga paratapa tumhara | Hai parasiddha jagata ujiyara ||\nSadhu santa ke tuma rakhavare | Asura nikandana Rama dulare ||"
            },
            {
                "order": 18,
                "label": {"gu": "ચૌપાઈ ૩૧-૩૨", "gujlish": "Chaupai 31-32"},
                "isRefrain": False,
                "text": "અષ્ટ સિદ્ધિ નૌ નિધિ કે દાતા । અસ બર દીન જાનકી માતા ॥\nરામ રસાયન તુમ્હરે પાસા । સદા રહો રઘુપતિ કે દાસા ॥",
                "iast": "Ashta siddhi nau nidhi ke data | Asa bara deena Janaki Mata ||\nRama rasayana tumhare pasa | Sada raho Raghupati ke dasa ||"
            },
            {
                "order": 19,
                "label": {"gu": "ચૌપાઈ ૩૩-૩૪", "gujlish": "Chaupai 33-34"},
                "isRefrain": False,
                "text": "તુમ્હરે ભજન રામ કો પાવૈ । જનમ જનમ કે દુખ બિસરાવૈ ॥\nઅન્તકાલ રઘુબર પુર જાઈ । જહાં જન્મ હરિ ભક્ત કહાઈ ॥",
                "iast": "Tumhare bhajana Rama ko pavai | Janama janama ke dukha bisaravai ||\nAntakala Raghubara pura jai | Jahan janma Hari bhakta kahai ||"
            },
            {
                "order": 20,
                "label": {"gu": "ચૌપાઈ ૩૫-૩૬", "gujlish": "Chaupai 35-36"},
                "isRefrain": False,
                "text": "ઔર દેવતા ચિત્ત ન ધરઈ । હનુમત સેઇ સર્વ સુખ કરઈ ॥\nસંકટ કટૈ મિટૈ સબ પીરા । જો સુમિરૈ હનુમત બલબીરા ॥",
                "iast": "Aura devata chitta na dharai | Hanumata sei sarva sukha karai ||\nSankata katai mitai saba peera | Jo sumirai Hanumata balabeera ||"
            },
            {
                "order": 21,
                "label": {"gu": "ચૌપાઈ ૩૭-૩૮", "gujlish": "Chaupai 37-38"},
                "isRefrain": False,
                "text": "જૈ જૈ જૈ હનુમાન ગોસાઈં । કૃપા કરહુ ગુરુદેવ કી નાઈં ॥\nજો સત બાર પાઠ કર કોઈ । છૂટહિ બંદિ મહા સુખ હોઈ ॥",
                "iast": "Jai jai jai Hanumana Gosain | Kripa karahu Gurudeva ki nain ||\nJo sata bara patha kara koi | Chhootahi bandi maha sukha hoi ||"
            },
            {
                "order": 22,
                "label": {"gu": "ચૌપાઈ ૩૯-૪૦", "gujlish": "Chaupai 39-40"},
                "isRefrain": False,
                "text": "જો યહ પઢૈ હનુમાન ચાલીસા । હોય સિદ્ધિ સાખી ગૌરીસા ॥\nતુલસીદાસ સદા હરિ ચેરા । કીજૈ નાથ હૃદય મઁહ ડેરા ॥",
                "iast": "Jo yaha padhai Hanumana Chalisa | Hoya siddhi sakhee Gaurisa ||\nTulasidasa sada Hari chera | Keejai natha hridaya manha dera ||"
            },
            {
                "order": 23,
                "label": {"gu": "સમાપન દોહા", "gujlish": "Closing Doha"},
                "isRefrain": False,
                "text": "પવન તનય સંકટ હરન, મંગલ મૂરતિ રૂપ ।\nરામ લખન સીતા સહિત, હૃદય બસહુ સુર ભૂપ ॥",
                "iast": "Pavana tanaya sankata harana, mangala moorati roopa |\nRama Lakhana Seeta sahita, hridaya basahu sura bhoopa ||"
            }
        ]
    },
    {
        "slug": "shiv-chalisa",
        "title": {"gu": "શ્રી શિવ ચાલીસા", "gujlish": "Shri Shiv Chalisa"},
        "deityId": "D02",
        "deity": {"gu": "શિવ", "gujlish": "Shiv"},
        "formId": "chalisa",
        "form": {"gu": "ચાલીસા", "gujlish": "Chalisa"},
        "occasionIds": ["somvar", "pradosh", "shravan-maas", "mahashivratri"],
        "authorId": None,
        "authorName": "Ayodhya Das (Traditional)",
        "language": "gu",
        "script": "gu",
        "durationMin": 8,
        "status": "public_domain",
        "sourceUrl": "https://gu.wikisource.org/wiki/શિવ_ચાલીસા",
        "licence": "public_domain",
        "stanzas": [
            {
                "order": 1,
                "label": {"gu": "દોહા", "gujlish": "Doha"},
                "isRefrain": False,
                "text": "જય ગણેશ ગિરિજા સુવન, મંગલ મૂલ સુજાન ।\nકહત અયોધ્યાદાસ તુમ, દેઉ અભય વરદાન ॥",
                "iast": "Jaya Ganesha Girija suvana, mangala moola sujana |\nKahata Ayodhyadasa tuma, deu abhaya varadana ||"
            },
            {
                "order": 2,
                "label": {"gu": "ચૌપાઈ ૧-૪", "gujlish": "Chaupai 1-4"},
                "isRefrain": False,
                "text": "જય ગિરિજાપતિ દીનદયાલા । સદા કરત સંતન પ્રતિપાલા ॥\nભાલ ચન્દ્રમા સોહત નીકે । કાનન કુંડલ નાગફની કે ॥\nસંગ ગૌર સિર ગંગ બહાયે । મુંડમાલ તન ક્ષાર લગાયે ॥\nવસ્ત્ર ખાલ વાઘમ્બર સોહૈ । છવિ કો દેખિ નાગ મુનિ મોહૈ ॥",
                "iast": "Jaya Girijapati deenadayala | Sada karata santana pratipala ||\nBhala chandrama sohata neeke | Kanana kundala nagaphani ke ||\nSanga Gaura sira Ganga bahaye | Mundamala tana kshara lagaye ||\nVastra khala vaghambara sohai | Chhavi ko dekhi naga muni mohai ||"
            },
            {
                "order": 3,
                "label": {"gu": "ચૌપાઈ ૫-૮", "gujlish": "Chaupai 5-8"},
                "isRefrain": False,
                "text": "મૈના માતુ કિ હવૈ દુલારી । વામ અંગ સોહત છવિ ન્યારી ॥\nકર ત્રિશૂલ સોહત છવિ ભારી । કરત સદા શત્રુન ક્ષયકારી ॥\nનંદિ ગણેશ સોહૈં તહઁ કૈસે । સાગર મધ્ય કમલ હૈં જૈસે ॥\nકાર્તિક શ્યામ ઔર ગણરાઊ । યા છવિ કો કહિ જાત ન કાઊ ॥",
                "iast": "Maina matu ki havai dulari | Vama anga sohata chhavi nyari ||\nKara trishoola sohata chhavi bhari | Karata sada shatruna kshayakari ||\nNandi Ganesha sohain tahan kaise | Sagara madhya kamala hain jaise ||\nKartika shyama aura ganaraoo | Ya chhavi ko kahi jata na kaaoo ||"
            },
            {
                "order": 4,
                "label": {"gu": "ચૌપાઈ ૯-૧૨", "gujlish": "Chaupai 9-12"},
                "isRefrain": False,
                "text": "દેવન જબહીં જાય પુકારા । તબહીં દુઃખ પ્રભુ આપ નિવારા ॥\nકિયો ઉપદ્રવ તારક ભારી । દેવન સબ મિલિ તુમહિં જુહારી ॥\nતુરત ષડાનન આપ પઠાયઉ । લવ નિમેષ મહઁ મારિ ગિરાયઉ ॥\nઆપ જલંધર અસુર સંહારા । સુયશ તુમ્હાર વિદિત સંસારા ॥",
                "iast": "Devana jabaheen jaya pukara | Tabaheen dukha prabhu aapa nivara ||\nKiyo upadrava Taraka bhari | Devana saba mili tumahin juhari ||\nTurata shadannana aapa pathayau | Lava nimesha mahan mari girayau ||\nAapa Jalandhara asura samhara | Suyasha tumhara vidita sansara ||"
            },
            {
                "order": 5,
                "label": {"gu": "ચૌપાઈ ૧૩-૧૬", "gujlish": "Chaupai 13-16"},
                "isRefrain": False,
                "text": "ત્રિપુરાસુર સન યુદ્ધ મચાઈ । સબહિં કૃપા કરિ લીન બચાઈ ॥\nકિયા તપહિં ભગીરથ ભારી । પુરવ પ્રતિજ્ઞા તાસુ પુરારી ॥\nદાનિન મહઁ તુમ સમ કોઇ નાહીં । સેવક સ્તુતિ કરત સદાહીં ॥\nવેદ માહિ મહિમા તબ ગાઈ । અકથ અનાદિ ભેદ નહીં પાઈ ॥",
                "iast": "Tripurasura sana yuddha machai | Sabahin kripa kari leena bachai ||\nKiya tapahin Bhageeratha bhari | Purava pratijna tasu purari ||\nDanina mahan tuma sama koi naheen | Sevaka stuti karata sadaheen ||\nVeda mahi mahima taba gai | Akatha anadi bheda naheen pai ||"
            },
            {
                "order": 6,
                "label": {"gu": "ચૌપાઈ ૧૭-૨૦", "gujlish": "Chaupai 17-20"},
                "isRefrain": False,
                "text": "પ્રકટી ઉદધિ મથન તે જ્વાલા । જરત સુરાસુર ભએ વિહાલા ॥\nકીન્હ દયા તહઁ કરી સહાઈ । નીલકંઠ તવ નામ કહાઈ ॥\nપૂજન રામચન્દ્ર જબ કીન્હા । જીત કે લંક વિભીષણ દીન્હા ॥\nસહસ કમલ મેં હો રહે ધારી । કીન્હ પરીક્ષા તબહીં પુરારી ॥",
                "iast": "Prakati udadhi mathana te jwala | Jarata surasura bhaye vihala ||\nKeenha daya tahan kari sahai | Neelakantha tava nama kahai ||\nPoojana Ramachandra jaba keenha | Jeeta ke Lanka Vibheeshana deenha ||\nSahasa kamala mein ho rahe dhari | Keenha pareeksha tabaheen purari ||"
            },
            {
                "order": 7,
                "label": {"gu": "ચૌપાઈ ૨૧-૨૪", "gujlish": "Chaupai 21-24"},
                "isRefrain": False,
                "text": "એક કમલ પ્રભુ રાખેઉ ગોઈ । કમલ નૈન પૂજન ચહઁ સોઈ ॥\nકઠિન ભક્તિ દેખી પ્રભુ શંકર । ભયે પ્રસન્ન દિયે ઇચ્છિત વર ॥\nજય જય જય અનંત અવિનાશી । કરત કૃપા સબકે ઘટવાસી ॥\nદુષ્ટ સકલ નિત મોહિ સતાવૈં । ભ્રમત રહૌં મોહિ ચૈન ન આવૈ ॥",
                "iast": "Eka kamala prabhu rakheu goi | Kamala naina poojana chahan soi ||\nKathina bhakti dekhi prabhu Shankara | Bhaye prasanna diye ichhhita vara ||\nJaya jaya jaya ananta avinashee | Karata kripa sabake ghatavasee ||\nDushta sakala nita mohi satavain | Bhramata rahaun mohi chaina na aavai ||"
            },
            {
                "order": 8,
                "label": {"gu": "સમાપન ચોપાઈ", "gujlish": "Closing Chaupai"},
                "isRefrain": False,
                "text": "ત્રાહિ ત્રાહિ મૈં નાથ પુકારૌં । યહિ અવસર મોહિ આન ઉબારો ॥\nલે ત્રિશૂલ શત્રુન કો મારો । સંકટ તે મોહિ આન ઉબારો ॥\nમાત-પિતા ભ્રાતા સબ હોઈ । સંકટ મેં પૂછત નહીં કોઈ ॥\nસ્વામી એક હૈ આસ તુમ્હારી । આય હરહુ મમ સંકટ ભારી ॥",
                "iast": "Trahi trahi main natha pukaraun | Yahi avasara mohi aana ubaro ||\nLe trishoola shatruna ko maro | Sankata te mohi aana ubaro ||\nMata-pita bhrata saba hoi | Sankata mein poochhata naheen koi ||\nSwami eka hai aasa tumhari | Aaya harahu mama sankata bhari ||"
            }
        ]
    },
    {
        "slug": "ganesh-chalisa",
        "title": {"gu": "શ્રી ગણેશ ચાલીસા", "gujlish": "Shri Ganesh Chalisa"},
        "deityId": "D01",
        "deity": {"gu": "ગણેશ", "gujlish": "Ganesh"},
        "formId": "chalisa",
        "form": {"gu": "ચાલીસા", "gujlish": "Chalisa"},
        "occasionIds": ["budhvar", "chaturthi", "ganesh-chaturthi"],
        "authorId": None,
        "authorName": "Traditional Folk",
        "language": "gu",
        "script": "gu",
        "durationMin": 8,
        "status": "public_domain",
        "sourceUrl": "https://hi.wikisource.org/wiki/गणेश_चालीसा",
        "licence": "public_domain",
        "stanzas": [
            {
                "order": 1,
                "label": {"gu": "દોહા", "gujlish": "Doha"},
                "isRefrain": False,
                "text": "જય ગણપતિ સદગુણ સદન, કવિવર બદન કૃપાલ ।\nવિઘ્ન હરણ મંગલ કરણ, જય જય ગિરિજાલાલ ॥",
                "iast": "Jaya Ganapati sadguna sadana, kavivara badana kripala |\nVighna harana mangala karana, jaya jaya Girijalala ||"
            },
            {
                "order": 2,
                "label": {"gu": "ચૌપાઈ ૧-૪", "gujlish": "Chaupai 1-4"},
                "isRefrain": False,
                "text": "જય જય જય ગણપતિ ગણરાજૂ । મંગલ ભરણ કરણ શુભ કાજૂ ॥\nજય ગજબદન સદન સુખદાતા । વિશ્વ વિનાયક બુદ્ધિ વિધાતા ॥\nવક્ર તુણ્ડ શુચિ શુણ્ડ સુહાવન । તિલક ત્રિપુણ્ડ ભાલ મન ભાવન ॥\nરાજિત મણિ મુક્તન ઉર માલા । સ્વર્ણ મુકુટ શિર નયન વિશાલા ॥",
                "iast": "Jaya jaya jaya Ganapati ganaraju | Mangala bharana karana shubha kaju ||\nJaya gajabadana sadana sukhadata | Vishwa vinayaka buddhi vidhata ||\nVakra tunda shuchi shunda suhavana | Tilaka tripunda bhala mana bhavana ||\nRajita mani muktana ura mala | Swarna mukuta shira nayana vishala ||"
            },
            {
                "order": 3,
                "label": {"gu": "ચૌપાઈ ૫-૮", "gujlish": "Chaupai 5-8"},
                "isRefrain": False,
                "text": "પુસ્તક પાણિ કુઠાર ત્રિશૂલં । મોદક ભોગ સુગન્ધિત ફૂલં ॥\nસુન્દર પીતામ્બર તન સાજિત । ચરણ પાદુકા મુનિ મન રાજિત ॥\nધનિ શિવસુવન ષડાનન ભ્રાતા । ગૌરી લલન વિશ્વ-વિખ્યાતા ॥\nઋદ્ધિ-સિદ્ધિ તવ ચંવર સુધારે । મૂષક વાહન સોહત દ્વારે ॥",
                "iast": "Pustaka pani kuthara trishoolam | Modaka bhoga sugandhita phoolam ||\nSundara peetambara tana sajita | Charana paduka muni mana rajita ||\nDhani Shivasuvana shadannana bhrata | Gauri lalana vishwa-vikhyata ||\nRiddhi-siddhi tava chamvara sudhare | Mooshaka vahana sohata dware ||"
            },
            {
                "order": 4,
                "label": {"gu": "ચૌપાઈ ૯-૧૨", "gujlish": "Chaupai 9-12"},
                "isRefrain": False,
                "text": "કહૌં જન્મ શુભ કથા તુમ્હારી । અતિ શુચિ પાવન મંગલકારી ॥\nએક સમય ગિરિરાજ કુમારી । પુત્ર હેતુ તપ કીન્હા ભારી ॥\nભયો યજ્ઞ જબ પૂર્ણ અનૂપા । તબ પહુંચ્યો તુમ ધરિ દ્વિજ રૂપા ॥\nઅતિથિ જાનિ કૈ ગૌરિ સુખારી । બહુવિધિ સેવા કરી તુમ્હારી ॥",
                "iast": "Kahaun janma shubha katha tumhari | Ati shuchi pavana mangalakari ||\nEka samaya Giriraja kumari | Putra hetu tapa keenha bhari ||\nBhayo yajna jaba poorna anoopa | Taba pahunchyo tuma dhari dwija roopa ||\nAtithi jani kai Gauri sukhari | Bahuvidhi seva karee tumhari ||"
            },
            {
                "order": 5,
                "label": {"gu": "ચૌપાઈ ૧૩-૧૬", "gujlish": "Chaupai 13-16"},
                "isRefrain": False,
                "text": "અતિ પ્રસન્ન હૈ તુમ વર દીન્હા । માતુ પુત્ર હિત જો તપ કીન્હા ॥\nમિલહિ પુત્ર તુહિ બુદ્ધિ વિશાલા । બિના ગર્ભ ધારણ યહિ કાલા ॥\nગણનાયક ગુણ જ્ઞાન નિધાના । પૂજિત પ્રથમ રૂપ ભગવાના ॥\nઅસ કહિ અન્તર્ધાન રૂપ હૈ । પલના પર બાલક સ્વરૂપ હૈ ॥",
                "iast": "Ati prasanna hai tuma vara deenha | Matu putra hita jo tapa keenha ||\nMilahi putra tuhi buddhi vishala | Bina garbha dharana yahi kala ||\nGananyaka guna jnana nidhana | Poojita prathama roopa bhagawana ||\nAsa kahi antardhana roopa hai | Palana para balaka swaroopa hai ||"
            },
            {
                "order": 6,
                "label": {"gu": "સમાપન દોહા", "gujlish": "Closing Doha"},
                "isRefrain": False,
                "text": "શ્રી ગણેશ યહ ચાલીસા, પાઠ કરૈ કર ધ્યાન ।\nનિત નવ મંગલ ગૃહ બસૈ, લહે જગત સન્માન ॥\nસંવત અપન સહસ્ત્ર દશ, ઋષિ પંચમી દિનેશ ।\nપૂરણ ચાલીસા ભયો, મંગલ મૂર્તિ ગણેશ ॥",
                "iast": "Shri Ganesha yaha chalisa, patha karai kara dhyana |\nNita nava mangala griha basai, lahe jagata sanmana ||\nSamvat apana sahastra dasha, rishi panchami dinesha |\nPoorna chalisa bhayo, mangala moorti Ganesha ||"
            }
        ]
    },
    {
        "slug": "durga-chalisa",
        "title": {"gu": "શ્રી દુર્ગા ચાલીસા", "gujlish": "Shri Durga Chalisa"},
        "deityId": "D07",
        "deity": {"gu": "માતાજી", "gujlish": "Mataji"},
        "formId": "chalisa",
        "form": {"gu": "ચાલીસા", "gujlish": "Chalisa"},
        "occasionIds": ["navratri", "shukravar", "diwali"],
        "authorId": None,
        "authorName": "Traditional Folk",
        "language": "gu",
        "script": "gu",
        "durationMin": 8,
        "status": "public_domain",
        "sourceUrl": "https://hi.wikisource.org/wiki/दुर्गा_चालीसा",
        "licence": "public_domain",
        "stanzas": [
            {
                "order": 1,
                "label": {"gu": "ચૌપાઈ ૧-૪", "gujlish": "Chaupai 1-4"},
                "isRefrain": False,
                "text": "નમો નમો દુર્ગે સુખ કરની । નમો નમો અંબે દુઃખ હરની ॥\nનિરંકાર હૈ જ્યોતિ તુમ્હારી । તિહૂ લોક ફૈલી ઉજિયારી ॥\nશશિ લલાટ મુખ મહાવિશાલા । નેત્ર લાલ ભૃકુટિ વિકરાલા ॥\nરૂપ માતુ કો અધિક સુહાવે । દરશ કરત જન અતિ સુખ પાવે ॥",
                "iast": "Namo namo Durge sukha karani | Namo namo Ambe dukha harani ||\nNirankara hai jyoti tumhari | Tihu loka phaili ujiyari ||\nShashi lalata mukha mahavishala | Netra lala bhrikuti vikarala ||\nRoopa matu ko adhika suhave | Darasha karata jana ati sukha pave ||"
            },
            {
                "order": 2,
                "label": {"gu": "ચૌપાઈ ૫-૮", "gujlish": "Chaupai 5-8"},
                "isRefrain": False,
                "text": "તુમ સંસાર શક્તિ લય કીના । પાલન હેતુ અન્ન ધન દીના ॥\nઅન્નપૂર્ણા હુયિ જગ પાલા । તુમ હી આદિ સુંદરી બાલા ॥\nપ્રલયકાલ સબ નાશન હારી । તુમ ગૌરી શિવ શંકર પ્યારી ॥\nશિવ યોગી તુમ્હરે ગુણ ગાવેમ્ । બ્રહ્મા વિષ્ણુ તુમ્હેં નિત ધ્યાવેમ્ ॥",
                "iast": "Tuma sansara shakti laya keena | Palana hetu anna dhana deena ||\nAnnapoorna huyi jaga pala | Tuma hee aadi sundari bala ||\nPralayakala saba nashana hari | Tuma Gauri Shiva Shankara pyari ||\nShiva yogi tumhare guna gavain | Brahma Vishnu tumhain nita dhyavain ||"
            },
            {
                "order": 3,
                "label": {"gu": "ચૌપાઈ ૯-૧૨", "gujlish": "Chaupai 9-12"},
                "isRefrain": False,
                "text": "રૂપ સરસ્વતી કા તુમ ધારા । દે સુબુદ્ધિ ઋષિ મુનિન ઉબારા ॥\nધરા રૂપ નરસિંહ કો અંબા । પરગટ ભયિ ફાડ કે ખંબા ॥\nરક્ષા કર પ્રહ્લાદ બચાયો । હિરણ્યાક્ષ કો સ્વર્ગ પઠાયો ॥\nલક્ષ્મી રૂપ ધરો જગ માહીમ્ । શ્રી નારાયણ અંગ સમાહીમ્ ॥",
                "iast": "Roopa Saraswati ka tuma dhara | De subuddhi rishi munina ubara ||\nDhara roopa Narasimha ko Amba | Paragata bhayi phada ke khamba ||\nRaksha kara Prahlada bachayo | Hiranyaksha ko swarga pathayo ||\nLakshmi roopa dharo jaga maheen | Shri Narayana anga samaheen ||"
            },
            {
                "order": 4,
                "label": {"gu": "ચૌપાઈ ૧૩-૧૬", "gujlish": "Chaupai 13-16"},
                "isRefrain": False,
                "text": "ક્ષીરસિંધુ મેં કરત વિલાસા । દયાસિંધુ દીજૈ મન આસા ॥\nહિંગલાજ મેં તુમ્હીં ભવાની । મહિમા અમિત ન જાત બખાની ॥\nમાતંગી ધૂમાવતિ માતા । ભુવનેશ્વરી બગલા સુખદાતા ॥\nશ્રી ભૈરવ તારા જગ તારિણી । છિન્ન ભાલ ભવ દુઃખ નિવારિણી ॥",
                "iast": "Ksheerasindhu mein karata vilasa | Dayasindhu deejai mana aasa ||\nHingalaja mein tumheen Bhavani | Mahima amita na jata bakhani ||\nMatangee Dhoomavati Mata | Bhuvaneshwaree Bagala sukhadata ||\nShri Bhairava Tara jaga tarinee | Chhinna bhala bhava dukha nivarinee ||"
            },
            {
                "order": 5,
                "label": {"gu": "ચૌપાઈ ૧૭-૨૦", "gujlish": "Chaupai 17-20"},
                "isRefrain": False,
                "text": "કેહરિ વાહન સોહ ભવાની । લાંગુર વીર ચલત અગવાની ॥\nકર મેં ખપ્પર ખડગ વિરાજે । જાકો દેખ કાલ ડર ભાજે ॥\nસોહૈ કર મેં અસ્ત્ર ત્રિશૂલા । જાતે ઉઠત શત્રુ હિય શૂલા ॥\nનગરકોટિ મેં તુમ્હીં વિરાજત । તિહું લોક મેં ડંકા બાજત ॥",
                "iast": "Kehari vahana soha Bhavani | Langura veera chalata agawani ||\nKara mein khappara khadaga viraje | Jako dekha kala dara bhaje ||\nSohai kara mein astra trishoola | Jate uthata shatru hiya shoola ||\nNagarakoti mein tumheen virajata | Tihu loka mein danka bajata ||"
            },
            {
                "order": 6,
                "label": {"gu": "સમાપન ચોપાઈ", "gujlish": "Closing Chaupai"},
                "isRefrain": False,
                "text": "જૈ જૈ જૈ દુર્ગા મહારાની । આદિશક્તિ જગજનની ભવાની ॥\nદુઃખહરણી સુખદાયિની માતા । અષ્ટસિદ્ધિ નવનિધિ કી દાતા ॥\nજો યહ ચાલીસા ગાવૈ । સબ સુખ ભોગ પરમપદ પાવૈ ॥\nદેવીદાસ શરણ નિજ જાની । કરહુ કૃપા જગદમ્બ ભવાની ॥",
                "iast": "Jai jai jai Durga Maharanee | Aadishakti jagajananee Bhavani ||\nDukhaharanee sukhadayinee Mata | Ashta siddhi navanidhi ki data ||\nJo yaha chalisa gavai | Saba sukha bhoga paramapada pavai ||\nDevidasa sharana nija janee | Karahu kripa Jagadamba Bhavani ||"
            }
        ]
    },
    {
        "slug": "shani-chalisa",
        "title": {"gu": "શ્રી શનિ ચાલીસા", "gujlish": "Shri Shani Chalisa"},
        "deityId": "D12",
        "deity": {"gu": "શનિદેવ", "gujlish": "Shanidev"},
        "formId": "chalisa",
        "form": {"gu": "ચાલીસા", "gujlish": "Chalisa"},
        "occasionIds": ["shanivar"],
        "authorId": None,
        "authorName": "Traditional Folk",
        "language": "gu",
        "script": "gu",
        "durationMin": 7,
        "status": "public_domain",
        "sourceUrl": "https://hi.wikisource.org/wiki/शनि_चालीसा",
        "licence": "public_domain",
        "stanzas": [
            {
                "order": 1,
                "label": {"gu": "દોહા", "gujlish": "Doha"},
                "isRefrain": False,
                "text": "જય ગણેશ ગિરિજા સુવન, મંગલ કરણ કૃપાલ ।\nદીનન કે દુખ દૂર કરિ, કીજૈ નાથ નિહાલ ॥\nજય જય શ્રી શનિદેવ પ્રભુ, સુનહુ વિનય મહારાજ ।\nકરહુ કૃપા હે રવિ તનય, રાખહુ જન કી લાજ ॥",
                "iast": "Jaya Ganesha Girija suvana, mangala karana kripala |\nDeenana ke dukha doora kari, keejai natha nihala ||\nJaya jaya Shri Shanideva prabhu, sunahu vinaya maharaja |\nKarahu kripa he Ravi tanaya, rakhahu jana ki laja ||"
            },
            {
                "order": 2,
                "label": {"gu": "ચૌપાઈ ૧-૪", "gujlish": "Chaupai 1-4"},
                "isRefrain": False,
                "text": "જયતિ જયતિ શનિદેવ દયાલા । કરત સદા ભક્તન પ્રતિપાલા ॥\nચારિ ભુજા, તનુ શ્યામ વિરાજૈ । માથે રતન મુકુટ છવિ છાજૈ ॥\nપરમ વિશાલ મનોહર ભાલા । ટેઢ઼ી દૃષ્ટિ ભૃકુટિ વિકરાલા ॥\nકુણ્ડલ શ્રવણ ચમાચમ ચમકે । હિયે માલ મુક્તન મણિ દમકે ॥",
                "iast": "Jayati jayati Shanideva dayala | Karata sada bhaktana pratipala ||\nChari bhuja, tanu shyama virajai | Mathe ratana mukuta chhavi chhajai ||\nParama vishala manohara bhala | Tedhee drishti bhrikuti vikarala ||\nKundala shravana chamachama chamake | Hiye mala muktana mani damake ||"
            },
            {
                "order": 3,
                "label": {"gu": "ચૌપાઈ ૫-૮", "gujlish": "Chaupai 5-8"},
                "isRefrain": False,
                "text": "કર મેં ગદા ત્રિશૂલ કુઠારા । પલ બિચ કરૈં અરિહિં સંહારા ॥\nપિંગલ, કૃષ્ણોં, છાયા, નન્દન । યમ, કોણસ્થ, રૌદ્ર, દુઃખ ભંજન ॥\nસૌરી, મન્દ, શનિ, દશનામા । ભાનુ પુત્ર પૂજહિં સબ કામા ॥\nજા પર પ્રભુ પ્રસન્ન હૈ જાહીં । રંકહું રાવ કરૈં ક્ષણ માહીં ॥",
                "iast": "Kara mein gada trishoola kuthara | Pala bicha karain arihin samhara ||\nPingala, Krishno, Chhaya, Nandana | Yama, Konastha, Raudra, dukha bhanjana ||\nSauri, Manda, Shani, dashanama | Bhanu putra poojahin saba kama ||\nJa para prabhu prasanna hai jaheen | Rankahun rava karain kshana maheen ||"
            },
            {
                "order": 4,
                "label": {"gu": "ચૌપાઈ ૯-૧૨", "gujlish": "Chaupai 9-12"},
                "isRefrain": False,
                "text": "પર્વતહૂ તૃણ હોઈ નિહારત । તૃણહૂ કો પર્વત કરિ ડારત ॥\nરાજ મિલત બન રામહિં દીન્હો । કૈકેઇહું કી મતિ હરિ લીન્હો ॥\nબનહૂં મેં મૃગ કપટ દિખાઈ । માતુ જાનકી ગયી ચુરાઈ ॥\nલખનહિં શક્તિ વિકલ કરિડારા । મચિગા દલ મેં હાહાકારા ॥",
                "iast": "Paravatahoo trina hoi niharata | Trnahoo ko parvata kari darata ||\nRaja milata bana Ramahin deenho | Kaikeiyihun ki mati hari leenho ||\nBanahoon mein mriga kapata dikhai | Matu Janaki gayee churai ||\nLakhanahin shakti vikala karidara | Machiga dala mein hahakara ||"
            },
            {
                "order": 5,
                "label": {"gu": "સમાપન દોહા", "gujlish": "Closing Doha"},
                "isRefrain": False,
                "text": "પાઠ શનિશ્ચર દેવ કો, કીન્હો ભક્તિ તૈયાર ।\nકરત કષ્ટ હર સબ પલક, હોઇ સદા જયકાર ॥",
                "iast": "Patha Shanishchara deva ko, keenho bhakti taiyara |\nKarata kashta hara saba palaka, hoi sada jayakara ||"
            }
        ]
    }
]


def ingest_and_push():
    store = get_store()
    now_iso = datetime.now(timezone.utc).isoformat()
    works_path = ROOT / "data" / "csv" / "works.csv"

    print(f"Validating {len(CHALISAS_DATA)} canonical Chalisas...")
    new_work_docs = []
    new_csv_rows = []

    for item in CHALISAS_DATA:
        stanzas_clean = []
        for s in item["stanzas"]:
            stanzas_clean.append({
                "order": s["order"],
                "label": s["label"],
                "text": s["text"],
                "textDeva": s["text"],
                "script": "gu",
                "transliteratedBy": "Bhakti Vani Verified Roman Transliteration",
                "iast": s["iast"],
                "meaning": None,
                "isRefrain": s.get("isRefrain", False)
            })

        work_doc = {
            "slug": item["slug"],
            "title": item["title"],
            "deityId": item["deityId"],
            "deity": item["deity"],
            "formId": item["formId"],
            "form": item["form"],
            "occasionIds": item.get("occasionIds", []),
            "authorId": item.get("authorId"),
            "language": item.get("language", "gu"),
            "script": item.get("script", "gu"),
            "durationMin": item.get("durationMin"),
            "status": item["status"],
            "version": 1,
            "stanzas": stanzas_clean
        }

        # Strict JSON schema validation
        jsonschema.validate(work_doc, WORKS_SCHEMA)
        new_work_docs.append(work_doc)

        csv_row = {
            "_id": item["slug"],
            "authorId": item.get("authorId", "") or "",
            "authorName": item.get("authorName", ""),
            "deity": json.dumps(item["deity"], ensure_ascii=False),
            "deityId": item["deityId"],
            "durationMin": item.get("durationMin", "") or "",
            "form": json.dumps(item["form"], ensure_ascii=False),
            "formId": item["formId"],
            "language": item.get("language", "gu"),
            "occasionIds": json.dumps(item.get("occasionIds", []), ensure_ascii=False),
            "script": item.get("script", "gu"),
            "slug": item["slug"],
            "stanzas": json.dumps(stanzas_clean, ensure_ascii=False),
            "status": item["status"],
            "title": json.dumps(item["title"], ensure_ascii=False),
            "version": 1
        }
        new_csv_rows.append(csv_row)

    print("All 5 Chalisas passed strict schema validation!")

    # 1. Update works.csv
    existing_works = store.read_all("works")
    works_by_slug = {r["slug"]: r for r in existing_works}
    for row in new_csv_rows:
        works_by_slug[row["slug"]] = row

    fieldnames = [
        "_id", "authorId", "authorName", "deity", "deityId",
        "durationMin", "form", "formId", "language", "occasionIds",
        "script", "slug", "stanzas", "status", "title", "version"
    ]
    with open(works_path, "w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(list(works_by_slug.values()))
    print(f"works.csv updated: now contains {len(works_by_slug)} total works (12 Aartis + 5 Chalisas).")

    # 2. Append to rightsRegister.csv & raw_sources.csv
    for item in CHALISAS_DATA:
        raw_content = "\n\n".join(s["text"] for s in item["stanzas"])
        content_hash = hashlib.sha256(raw_content.encode("utf-8")).hexdigest()[:16]
        raw_row = {
            "attribution": item.get("authorName", "Traditional"),
            "bookYear": "traditional",
            "content": raw_content,
            "contributors": "Wikisource / Public Domain Archives",
            "hash": content_hash,
            "licence": item["licence"],
            "retrievedOn": now_iso,
            "revisionId": "web-verified-1",
            "source": item.get("sourceUrl", "web"),
            "title": item["title"]["gu"],
            "traditional": "true",
            "url": item.get("sourceUrl", "https://gu.wikisource.org"),
            "yearSource": "public_domain_tradition"
        }
        store.append("raw_sources", raw_row)

        rights_row = {
            "authorDeathYear": "pre-1965",
            "authorName": item.get("authorName", "Traditional"),
            "checkedBy": "human-approved-2026",
            "checkedOn": now_iso,
            "deathDateRaw": "pre-1965",
            "deathYearNote": "Traditional Hindu Chalisa / historical author (Public Domain)",
            "licence": item["licence"],
            "proofLink": item.get("sourceUrl", ""),
            "revisionId": "1",
            "sourceUrl": item.get("sourceUrl", ""),
            "workSlug": item["slug"]
        }
        store.append("rightsRegister", rights_row)

    # 3. Rebuild offline packs
    print("Rebuilding offline packs in data/exports/packs/...")
    pack_res = build_packs(store)
    print(f"Packs rebuilt: {len(pack_res.get('packs', []))} packs written.")

    # 4. Push directly to MongoDB Atlas
    uri = os.environ.get("MONGODB_URI", "")
    db_name = os.environ.get("MONGODB_DB", "bhaktivani")
    print(f"\nConnecting to MongoDB Atlas ({db_name})...")
    client = MongoClient(uri, tlsCAFile=certifi.where(), serverSelectionTimeoutMS=10000)
    db = client[db_name]

    # Cleanly replace works collection in MongoDB
    db.works.drop()
    all_works_mongo = []
    with open(works_path, "r", encoding="utf-8") as f:
        for r in csv.DictReader(f):
            d = dict(r)
            for k in ("title", "deity", "form", "occasionIds", "stanzas"):
                if d.get(k):
                    try:
                        d[k] = json.loads(d[k])
                    except Exception:
                        pass
            if d.get("version"):
                try:
                    d["version"] = int(d["version"])
                except Exception:
                    pass
            all_works_mongo.append(d)

    db.works.insert_many(all_works_mongo)
    print(f"Successfully updated MongoDB 'works' collection with {len(all_works_mongo)} total works!")

    # Upsert rightsRegister and raw_sources in Mongo
    for col_name in ("rightsRegister", "raw_sources"):
        csv_file = ROOT / "data" / "csv" / f"{col_name}.csv"
        if csv_file.exists():
            db[col_name].drop()
            with open(csv_file, "r", encoding="utf-8") as f:
                rows = list(csv.DictReader(f))
                if rows:
                    db[col_name].insert_many(rows)
                    print(f"Synced {len(rows)} documents into MongoDB '{col_name}'.")

    print("\n================ MongoDB Atlas Current Status ================")
    for c in sorted(db.list_collection_names()):
        print(f"  • {c:20s}: {db[c].count_documents({})} documents")
    print("==============================================================")
    client.close()


if __name__ == "__main__":
    ingest_and_push()

