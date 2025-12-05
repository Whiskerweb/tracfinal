#!/usr/bin/env tsx
/**
 * Script to rebrand startup-facing UI terminology
 * 
 * This script performs safe string replacements to convert:
 * - "Partner" → "Student" (in UI text only)
 * - "Partner Program" → "Student Program"
 * - "Dub Partners" → "Traaaction"
 * 
 * IMPORTANT: This does NOT modify:
 * - Database models or types
 * - API endpoints
 * - Variable/function names
 * - Import statements
 */

import * as fs from "fs";
import * as path from "path";
import { glob } from "glob";

// UI text replacements (case-sensitive)
const UI_REPLACEMENTS: Array<[RegExp, string]> = [
  // Titles and headings
  [/title="Partners"/g, 'title="Students"'],
  [/title="Partner"/g, 'title="Student"'],
  [/"Partner Program"/g, '"Student Program"'],
  [/"partner program"/g, '"student program"'],
  
  // Messages and descriptions
  [/Ban partner/g, "Ban student"],
  [/ban partner/g, "ban student"],
  [/Invite partner/g, "Invite student"],
  [/invite partner/g, "invite student"],
  [/Partner banned/g, "Student banned"],
  [/partner banned/g, "student banned"],
  [/Archive partner/g, "Archive student"],
  [/Reactivate partner/g, "Reactivate student"],
  [/Remove partner/g, "Remove student"],
  [/Deactivate partner/g, "Deactivate student"],
  [/Unban partner/g, "Unban student"],
  
  // Button text
  [/Approve partners/g, "Approve students"],
  [/Ban partners/g, "Ban students"],
  [/Export partners/g, "Export students"],
  
  // Descriptions
  [/all your partners/g, "all your students"],
  [/your partner program/g, "your student program"],
  [/Dub Partners/g, "Traaaction"],
  [/affiliate program/g, "student program"],
  
  // Placeholder text
  [/Select partners/g, "Select students"],
];

// Directories to process
const DIRECTORIES_TO_PROCESS = [
  "apps/web/app/app.dub.co/(dashboard)/[slug]/(ee)/program",
  "apps/web/ui/modals",
];

// File patterns to include
const FILE_PATTERNS = ["**/*.tsx", "**/*.ts"];

// File patterns to exclude
const EXCLUDE_PATTERNS = [
  "**/node_modules/**",
  "**/dist/**",
  "**/.next/**",
  "**/types.ts",
  "**/schemas/**",
];

async function processFile(filePath: string): Promise<boolean> {
  try {
    let content = fs.readFileSync(filePath, "utf-8");
    let modified = false;

    // Apply all replacements
    for (const [pattern, replacement] of UI_REPLACEMENTS) {
      if (pattern.test(content)) {
        content = content.replace(pattern, replacement);
        modified = true;
      }
    }

    if (modified) {
      fs.writeFileSync(filePath, content, "utf-8");
      console.log(`✓ Updated: ${filePath}`);
      return true;
    }

    return false;
  } catch (error) {
    console.error(`✗ Error processing ${filePath}:`, error);
    return false;
  }
}

async function main() {
  console.log("🚀 Starting UI rebranding for startup-facing interface...\n");

  let totalProcessed = 0;
  let totalModified = 0;

  for (const dir of DIRECTORIES_TO_PROCESS) {
    console.log(`\n📂 Processing directory: ${dir}`);

    for (const pattern of FILE_PATTERNS) {
      const fullPattern = path.join(process.cwd(), dir, pattern);
      const files = await glob(fullPattern, {
        ignore: EXCLUDE_PATTERNS,
      });

      for (const file of files) {
        totalProcessed++;
        const wasModified = await processFile(file);
        if (wasModified) {
          totalModified++;
        }
      }
    }
  }

  console.log(`\n✅ Done!`);
  console.log(`   Files processed: ${totalProcessed}`);
  console.log(`   Files modified: ${totalModified}`);
  console.log(
    `\n⚠️  Remember to test the application and check for any issues.`
  );
}

main().catch((error) => {
  console.error("Fatal error:", error);
  process.exit(1);
});


