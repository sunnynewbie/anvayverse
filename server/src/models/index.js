const mongoose = require('mongoose');
const { Schema } = mongoose;

// Response and entity models mirroring the latest scrapper structures and MongoDB collections

const labelSchema = new mongoose.Schema({
  gu: { type: String, required: true },
  gujlish: { type: String, required: true },
  hi: { type: String, default: null },
  sa: { type: String, default: null },
  mr: { type: String, default: null },
  bn: { type: String, default: null },
  ta: { type: String, default: null },
  te: { type: String, default: null },
  en: { type: String, default: null },
}, { _id: false });

const workStanzaSchema = new mongoose.Schema({
  order: { type: Number, required: true },
  label: { type: labelSchema, default: () => ({}) },
  text: { type: String, required: true },
  textDeva: { type: String, default: null },
  script: { type: String, enum: ['gu', 'deva'], default: 'gu' },
  transliteratedBy: { type: String, default: null },
  iast: { type: String, default: null },
  meaning: { type: Schema.Types.Mixed, default: null },
  isRefrain: { type: Boolean, default: false },
}, { _id: false });

const workSchema = new mongoose.Schema({
  slug: { type: String, required: true, unique: true },
  title: { type: labelSchema, required: true },
  deityId: { type: String, required: true },
  deity: { type: labelSchema },
  formId: { type: String, required: true },
  form: { type: labelSchema },
  occasionIds: [{ type: String }],
  authorId: { type: String, default: null },
  authorName: { type: String, default: null },
  language: {
    type: String,
    enum: ['gu', 'hi', 'sa', 'mr', 'bn', 'ta', 'te', 'en', 'awadhi'],
    default: 'gu',
  },
  script: {
    type: String,
    enum: ['gu', 'deva', 'latn', 'beng', 'tamld', 'telu'],
    default: 'gu',
  },
  durationMin: { type: Schema.Types.Mixed, default: null },
  status: {
    type: String,
    enum: ['public_domain', 'permission_granted', 'own_content', 'licensed', 'pending', 'blocked'],
    default: 'public_domain',
  },
  sourceUrl: { type: String, default: null },
  licence: { type: String, default: 'public_domain' },
  version: { type: Number, default: 1 },
  stanzas: [workStanzaSchema],
  createdAt: { type: Date, default: Date.now },
  updatedAt: { type: Date, default: Date.now },
}, { timestamps: true });



const deitySchema = new mongoose.Schema({
  id: { type: String, required: true, unique: true },
  parentId: { type: String, default: null },
  gu: { type: String, required: true },
  gujlish: { type: String, required: true },
  name: { type: labelSchema },
}, { _id: false });

const formSchema = new mongoose.Schema({
  id: { type: String, required: true, unique: true },
  gu: { type: String, required: true },
  gujlish: { type: String, required: true },
  name: { type: labelSchema },
}, { _id: false });

const occasionSchema = new mongoose.Schema({
  id: { type: String, required: true, unique: true },
  group: { type: String, default: null },
  group_gu: { type: String, default: null },
  gu: { type: String, required: true },
  gujlish: { type: String, required: true },
  name: { type: labelSchema },
}, { _id: false });

const rightsSchema = new mongoose.Schema({
  workSlug: { type: String, required: true, unique: true },
  authorName: { type: String, default: 'Traditional' },
  authorDeathYear: { type: Schema.Types.Mixed, default: null },
  deathDateRaw: { type: String, default: null },
  deathYearNote: { type: String, default: null },
  licence: { type: String, default: 'public_domain' },
  proofLink: { type: String, default: null },
  sourceUrl: { type: String, default: null },
  checkedBy: { type: String, default: null },
  checkedOn: { type: String, default: null },
  revisionId: { type: String, default: null },
}, { _id: false });

const candidateWorkSchema = new mongoose.Schema({
  slug: { type: String, required: true, unique: true },
  title: { type: labelSchema, required: true },
  deityId: { type: String },
  deity: { type: labelSchema },
  formId: { type: String },
  form: { type: labelSchema },
  occasionIds: [{ type: String }],
  authorId: { type: String, default: null },
  authorName: { type: String, default: null },
  language: { type: String, default: 'gu' },
  status: { type: String, default: 'pending' },
  version: { type: Number, default: 1 },
  gate: { type: String, default: null },
  reasons: { type: Schema.Types.Mixed, default: [] },
  scores: { type: Schema.Types.Mixed, default: {} },
  needsLabelReview: { type: Boolean, default: false },
  stanzas: [workStanzaSchema],
}, { _id: false });

const rawSourceSchema = new mongoose.Schema({
  _id: { type: Schema.Types.Mixed },
  url: { type: String },
  title: { type: String },
  title_gujlish: { type: String },
  content: { type: String },
  relation: { type: String },
  deityIds: [{ type: String }],
  formIds: [{ type: String }],
  licence: { type: String },
  language: { type: String },
  occasionIds: [{ type: String }],
  author: { type: String },
  authorDeathYear: { type: Schema.Types.Mixed, default: null },
  hash: { type: String },
  sourceBatch: { type: String },
  retrievedAt: { type: String },
  revisionId: { type: String, default: null },
  sourceName: { type: String },
}, { _id: false });

const versionSchema = new mongoose.Schema({
  version: { type: Number, required: true },
  releasedAt: { type: String, default: () => new Date().toISOString() },
  date: { type: String },
  notes: { type: String },
  changeList: { type: String },
}, { _id: false });

const errorSchema = new mongoose.Schema({
  error: { type: String, required: true },
}, { _id: false });

const healthSchema = new mongoose.Schema({
  ok: { type: Boolean, required: true },
  service: { type: String, required: true },
  db: { type: String, required: true },
}, { _id: false });

const successSchema = new mongoose.Schema({
  message: { type: String, required: true },
  data: { type: Schema.Types.Mixed },
}, { _id: false });

const mediaAssetSchema = new mongoose.Schema({
  _id: { type: String, required: true },
  title: {
    gu: { type: String },
    gujlish: { type: String },
  },
  category: { type: String, required: true },
  categoryId: { type: String, required: true },
  subCategory: { type: String, default: null },
  screenContext: { type: String },
  figmaNodeId: { type: String },
  imageRef: { type: String },
  fileName: { type: String, required: true },
  assetPath: { type: String, required: true },
  dimensions: {
    width: { type: Number },
    height: { type: Number },
  },
  format: { type: String, default: 'png' },
  tags: [{ type: String }],
}, { _id: false });

module.exports = {
  Work: workSchema,
  WorkStanza: workStanzaSchema,
  Label: labelSchema,
  Deity: deitySchema,
  Form: formSchema,
  Occasion: occasionSchema,
  Rights: rightsSchema,
  CandidateWork: candidateWorkSchema,
  RawSource: rawSourceSchema,
  Version: versionSchema,
  MediaAsset: mediaAssetSchema,
  Error: errorSchema,
  Health: healthSchema,
  Success: successSchema,
};
